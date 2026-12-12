// YNOLarp account erasure preview. SPDX-License-Identifier: AGPL-3.0-or-later
package server

import "net/http"

// This endpoint is an inventory only. It never deletes records or files.
func larpErasurePreview(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		larpReply(w, 405, "GET required")
		return
	}
	pd, ok := larpRequireAdmin(w, r)
	if !ok {
		return
	}
	id := r.URL.Query().Get("id")
	if !larpID.MatchString(id) || id == pd.Uuid {
		larpReply(w, 400, "Invalid target")
		return
	}
	ctx := r.Context()
	var rank int
	if err := db.QueryRowContext(ctx, "SELECT p.rank FROM players p JOIN accounts a ON a.uuid=p.uuid WHERE p.uuid=?", id).Scan(&rank); err != nil {
		larpReply(w, 404, "Account not found or unavailable")
		return
	}
	if rank >= larpAdminRank || rank >= pd.Rank {
		larpReply(w, 403, "Protected account")
		return
	}
	type category struct {
		Label string `json:"label"`
		Count int64 `json:"count"`
	}
	// All SQL is fixed; the account identifier is bound as a parameter.
	checks := []struct {
		label, query string
		two bool
	}{
		{"Account", "SELECT COUNT(*) FROM accounts WHERE uuid=?", false},
		{"Player record", "SELECT COUNT(*) FROM players WHERE uuid=?", false},
		{"Chat messages", "SELECT COUNT(*) FROM chatMessages WHERE uuid=?", false},
		{"Friends", "SELECT COUNT(*) FROM playerFriends WHERE uuid=? OR targetUuid=?", true},
		{"Blocks", "SELECT COUNT(*) FROM playerBlocks WHERE uuid=? OR targetUuid=?", true},
		{"Reports involving account", "SELECT COUNT(*) FROM playerReports WHERE uuid=? OR targetUuid=?", true},
		{"Moderation records", "SELECT COUNT(*) FROM playerModerationActions WHERE uuid=?", false},
		{"Game profiles", "SELECT COUNT(*) FROM playerGameData WHERE uuid=?", false},
		{"Visited locations", "SELECT COUNT(*) FROM playerGameLocations WHERE uuid=?", false},
		{"Badges", "SELECT COUNT(*) FROM playerBadges WHERE uuid=?", false},
		{"Badge presets", "SELECT COUNT(*) FROM playerBadgePresets WHERE uuid=?", false},
		{"Tags", "SELECT COUNT(*) FROM playerTags WHERE uuid=?", false},
		{"Event completions", "SELECT COUNT(*) FROM eventCompletions WHERE uuid=?", false},
		{"Event locations", "SELECT COUNT(*) FROM playerEventLocations WHERE uuid=?", false},
		{"Minigame scores", "SELECT COUNT(*) FROM playerMinigameScores WHERE uuid=?", false},
		{"Time trials", "SELECT COUNT(*) FROM playerTimeTrials WHERE uuid=?", false},
		{"Party memberships", "SELECT COUNT(*) FROM partyMembers WHERE uuid=?", false},
		{"Owned parties", "SELECT COUNT(*) FROM parties WHERE owner=?", false},
		{"Owned schedules", "SELECT COUNT(*) FROM schedules WHERE ownerUuid=?", false},
		{"Schedule follows", "SELECT COUNT(*) FROM playerScheduleFollows WHERE uuid=?", false},
		{"Screenshots", "SELECT COUNT(*) FROM playerScreenshots WHERE uuid=?", false},
		{"Screenshot likes", "SELECT COUNT(*) FROM playerScreenshotLikes WHERE uuid=?", false},
		{"Push subscriptions", "SELECT COUNT(*) FROM pushSubscriptions WHERE uuid=?", false},
	}
	out := make([]category, 0, len(checks))
	for _, check := range checks {
		args := []any{id}
		if check.two {
			args = append(args, id)
		}
		var n int64
		if err := db.QueryRowContext(ctx, check.query, args...).Scan(&n); err != nil {
			larpReply(w, 500, "Unable to inventory account data")
			return
		}
		out = append(out, category{check.label, n})
	}
	_, online := clients.LoadOK(id)
	larpSocialJSON(w, map[string]any{"categories": out, "online": online, "readOnly": true, "note": "Database counts only. Saves, screenshot files, indirect references, logs and backups require separate review. No data has been deleted."})
}

func init() {
	http.HandleFunc("/api/larp/admin/erasure-preview", larpErasurePreview)
}
