// YNOLarp administration. SPDX-License-Identifier: AGPL-3.0-or-later
package server

import (
	"encoding/json"
	"io"
	"net/http"
	"strconv"
	"strings"
	"sync"
)

const larpAdminRank = 2

var larpAdminMu sync.Mutex

type larpAdminPlayer struct {
	ID     string `json:"id"`
	Name   string `json:"name"`
	Rank   int    `json:"rank"`
	Online bool   `json:"online"`
	Banned bool   `json:"banned"`
	Muted  bool   `json:"muted"`
}

func larpRequireAdmin(w http.ResponseWriter, r *http.Request) (PlayerData, bool) {
	w.Header().Set("Cache-Control", "no-store")
	pd, err := getAuthenticatedPlayerData(r)
	if err != nil || !pd.Registered || pd.Banned || pd.Rank < larpAdminRank {
		larpReply(w, http.StatusForbidden, "Administrator access required")
		return PlayerData{}, false
	}
	return pd, true
}

func larpAdminList(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		larpReply(w, 405, "GET required")
		return
	}
	pd, ok := larpRequireAdmin(w, r)
	if !ok {
		return
	}
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	if len(q) > 64 {
		larpReply(w, 400, "Search too long")
		return
	}
	// LOCATE treats search text literally (no wildcard expansion).
	page := 0
	if raw := r.URL.Query().Get("page"); raw != "" {
		n, err := strconv.Atoi(raw)
		if err != nil || n < 0 || n > 100000 {
			larpReply(w, 400, "Invalid page")
			return
		}
		page = n
	}
	ctx := r.Context()
	var total, banned, muted, matching int
	err := db.QueryRowContext(ctx, `SELECT COUNT(*), COUNT(CASE WHEN p.banned=1 THEN 1 END), COUNT(CASE WHEN p.muted=1 THEN 1 END) FROM accounts a JOIN players p ON p.uuid=a.uuid`).Scan(&total, &banned, &muted)
	if err != nil {
		larpReply(w, 500, "Database unavailable")
		return
	}
	err = db.QueryRowContext(ctx, `SELECT COUNT(*) FROM accounts a WHERE (? = '' OR LOCATE(?,a.user)>0)`, q, q).Scan(&matching)
	if err != nil {
		larpReply(w, 500, "Database unavailable")
		return
	}
	rows, err := db.QueryContext(ctx, `SELECT a.uuid,a.user,p.rank,p.banned,p.muted FROM accounts a JOIN players p ON p.uuid=a.uuid WHERE (? = '' OR LOCATE(?,a.user)>0) ORDER BY a.user,a.uuid LIMIT 100 OFFSET ?`, q, q, page*100)
	if err != nil {
		larpReply(w, 500, "Database unavailable")
		return
	}
	defer rows.Close()
	active := clients.GetClone()
	out := make([]larpAdminPlayer, 0)
	for rows.Next() {
		var p larpAdminPlayer
		if rows.Scan(&p.ID, &p.Name, &p.Rank, &p.Banned, &p.Muted) != nil {
			larpReply(w, 500, "Database unavailable")
			return
		}
		_, p.Online = active[p.ID]
		out = append(out, p)
	}
	if rows.Err() != nil {
		larpReply(w, 500, "Database unavailable")
		return
	}
	larpSocialJSON(w, map[string]any{"admin": pd.Name, "rank": pd.Rank, "id": pd.Uuid, "accounts": total, "online": len(active), "banned": banned, "muted": muted, "matching": matching, "players": out})
}

func larpAdminAction(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		larpReply(w, 405, "POST required")
		return
	}
	if !larpSameOrigin(r) {
		larpReply(w, 403, "Origin rejected")
		return
	}
	// Serialize moderation actions; recheck current DB permissions every request.
	larpAdminMu.Lock()
	defer larpAdminMu.Unlock()
	pd, ok := larpRequireAdmin(w, r)
	if !ok {
		return
	}
	var form struct {
		ID     string `json:"id"`
		Action string `json:"action"`
	}
	dec := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1024))
	dec.DisallowUnknownFields()
	if dec.Decode(&form) != nil || !larpID.MatchString(form.ID) || form.ID == pd.Uuid {
		larpReply(w, 400, "Invalid target")
		return
	}
	var extra any
	if dec.Decode(&extra) != io.EOF {
		larpReply(w, 400, "Invalid request")
		return
	}
	var rank int
	if db.QueryRowContext(r.Context(), `SELECT p.rank FROM players p JOIN accounts a ON a.uuid=p.uuid WHERE p.uuid=?`, form.ID).Scan(&rank) != nil {
		larpReply(w, 404, "Account not found")
		return
	}
	if rank >= larpAdminRank || rank >= pd.Rank {
		larpReply(w, 403, "Protected account")
		return
	}
	var query string
	switch form.Action {
	case "ban":
		query = "UPDATE players SET banned=1 WHERE uuid=? AND `rank`<2"
	case "unban":
		query = "UPDATE players SET banned=0 WHERE uuid=? AND `rank`<2"
	case "mute":
		query = "UPDATE players SET muted=1 WHERE uuid=? AND `rank`<2"
	case "unmute":
		query = "UPDATE players SET muted=0 WHERE uuid=? AND `rank`<2"
	default:
		larpReply(w, 400, "Unknown action")
		return
	}
	if _, err := db.ExecContext(r.Context(), query, form.ID); err != nil {
		larpReply(w, 500, "Unable to update account")
		return
	}
	// Reconnect on next page load to get fresh moderation flags. Session context
	// also cancels its room connection, so no stale in-memory mute is retained.
	if c, exists := clients.LoadOK(form.ID); exists {
		c.cancel()
		_ = c.conn.Close()
	}
	writeLog(pd.Uuid, "larp-admin", form.Action+" "+form.ID, 200)
	larpReply(w, 200, "Account updated. Active session disconnected if present.")
}

func init() {
	http.HandleFunc("/api/larp/admin/users", larpAdminList)
	http.HandleFunc("/api/larp/admin/action", larpAdminAction)
}
