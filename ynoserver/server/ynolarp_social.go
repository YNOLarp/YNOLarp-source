// YNOLarp social endpoints. SPDX-License-Identifier: AGPL-3.0-or-later
package server

import (
	"encoding/json"
	"io"
	"net/http"
	"sort"
)

type larpSocialPlayer struct {
	Name    string `json:"name"`
	Account bool   `json:"account"`
	Online  bool   `json:"online"`
	Status  string `json:"status,omitempty"`
	Self    bool   `json:"self,omitempty"`
}

func larpSocialJSON(w http.ResponseWriter, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	_ = json.NewEncoder(w).Encode(data)
}

func larpOnline(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		larpReply(w, 405, "GET required")
		return
	}
	pd, err := getPlayerData(r)
	if err != nil || pd.Banned {
		larpReply(w, 403, "Access denied")
		return
	}
	active := clients.GetClone()
	rows, err := db.QueryContext(r.Context(), `SELECT pg.uuid, COALESCE(a.user,pg.name,''), a.uuid IS NOT NULL
 FROM playerGameData pg JOIN players p ON p.uuid=pg.uuid LEFT JOIN accounts a ON a.uuid=pg.uuid
 WHERE pg.game=? AND pg.online=1 AND p.banned=0 AND NOT EXISTS
 (SELECT 1 FROM playerBlocks b WHERE (b.uuid=? AND b.targetUuid=pg.uuid) OR (b.targetUuid=? AND b.uuid=pg.uuid))`, config.gameName, pd.Uuid, pd.Uuid)
	if err != nil {
		larpReply(w, 500, "Player list unavailable")
		return
	}
	defer rows.Close()
	out := make([]larpSocialPlayer, 0)
	for rows.Next() {
		var id, name string
		var account bool
		if rows.Scan(&id, &name, &account) != nil {
			larpReply(w, 500, "Player list unavailable")
			return
		}
		if _, ok := active[id]; !ok {
			continue
		}
		if name == "" {
			name = "Guest"
		}
		out = append(out, larpSocialPlayer{Name: name, Account: account, Online: true, Self: id == pd.Uuid})
	}
	if rows.Err() != nil {
		larpReply(w, 500, "Player list unavailable")
		return
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].Name < out[j].Name })
	larpSocialJSON(w, out)
}

func larpFriends(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet && r.Method != http.MethodPost {
		larpReply(w, 405, "Method not allowed")
		return
	}
	if r.Method == http.MethodPost && !larpSameOrigin(r) {
		larpReply(w, 403, "Origin rejected")
		return
	}
	pd, err := getAuthenticatedPlayerData(r)
	if err != nil || !pd.Registered || pd.Banned {
		larpReply(w, 401, "Sign in first")
		return
	}
	if r.Method == http.MethodPost {
		if !larpAllowed("social:" + pd.Uuid) {
			larpReply(w, 429, "Too many requests. Try again in a minute.")
			return
		}
		var form struct {
			Username string `json:"username"`
			Action   string `json:"action"`
		}
		decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1024))
		decoder.DisallowUnknownFields()
		var extra any
		if decoder.Decode(&form) != nil || decoder.Decode(&extra) != io.EOF || !larpUser.MatchString(form.Username) || (form.Action != "add" && form.Action != "remove") {
			larpReply(w, 400, "Invalid request")
			return
		}
		var id string
		err = db.QueryRowContext(r.Context(), "SELECT a.uuid FROM accounts a JOIN players p ON p.uuid=a.uuid WHERE a.user=? AND p.banned=0", form.Username).Scan(&id)
		if err != nil || id == pd.Uuid {
			larpReply(w, 400, "User unavailable")
			return
		}
		if form.Action == "add" {
			var blocks int
			err = db.QueryRowContext(r.Context(), "SELECT COUNT(*) FROM playerBlocks WHERE (uuid=? AND targetUuid=?) OR (uuid=? AND targetUuid=?)", pd.Uuid, id, id, pd.Uuid).Scan(&blocks)
			if err != nil || blocks > 0 {
				larpReply(w, 403, "Request unavailable")
				return
			}
			err = addPlayerFriend(pd.Uuid, id)
		} else {
			err = removePlayerFriend(pd.Uuid, id)
		}
		if err != nil {
			larpReply(w, 500, "Could not update friends")
			return
		}
		larpReply(w, 200, "Friends updated")
		return
	}
	rows, err := db.QueryContext(r.Context(), `SELECT a.uuid,a.user,f.uuid=?,f.accepted FROM playerFriends f
 JOIN accounts a ON a.uuid=CASE WHEN f.uuid=? THEN f.targetUuid ELSE f.uuid END
 JOIN players p ON p.uuid=a.uuid
 WHERE (f.uuid=? OR f.targetUuid=?) AND p.banned=0 AND NOT EXISTS
 (SELECT 1 FROM playerBlocks b WHERE (b.uuid=? AND b.targetUuid=a.uuid) OR (b.targetUuid=? AND b.uuid=a.uuid))`, pd.Uuid, pd.Uuid, pd.Uuid, pd.Uuid, pd.Uuid, pd.Uuid)
	if err != nil {
		larpReply(w, 500, "Friends unavailable")
		return
	}
	defer rows.Close()
	active := clients.GetClone()
	byID := map[string]larpSocialPlayer{}
	for rows.Next() {
		var id, name string
		var outgoing, accepted bool
		if rows.Scan(&id, &name, &outgoing, &accepted) != nil {
			larpReply(w, 500, "Friends unavailable")
			return
		}
		_, online := active[id]
		status := "incoming"
		if outgoing {
			status = "pending"
		}
		if accepted {
			status = "friend"
		}
		if previous, ok := byID[id]; ok && (previous.Status == "friend" || (previous.Status == "incoming" && status == "pending")) {
			continue
		}
		byID[id] = larpSocialPlayer{Name: name, Account: true, Online: online, Status: status}
	}
	if rows.Err() != nil {
		larpReply(w, 500, "Friends unavailable")
		return
	}
	out := make([]larpSocialPlayer, 0, len(byID))
	for _, p := range byID {
		out = append(out, p)
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].Name < out[j].Name })
	larpSocialJSON(w, out)
}

func init() {
	http.HandleFunc("/api/larp/online", larpOnline)
	http.HandleFunc("/api/larp/friends", larpFriends)
}
