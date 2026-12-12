// YNOLarp local account and save endpoints. SPDX-License-Identifier: AGPL-3.0-or-later
package server

import (
	"bytes"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"sync"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"golang.org/x/crypto/bcrypt"
)

var larpUser = regexp.MustCompile(`^[A-Za-z0-9]{3,16}$`)
var larpID = regexp.MustCompile(`^[A-Za-z0-9]{16}$`)
var larpLimit = struct {
	sync.Mutex
	attempts map[string][]time.Time
}{attempts: make(map[string][]time.Time)}
var larpWorkers = make(chan struct{}, 2)

func larpSameOrigin(r *http.Request) bool {
	o, err := url.Parse(r.Header.Get("Origin"))
	if err != nil || o == nil {
		return false
	}
	scheme := "http"
	if r.TLS != nil || r.Header.Get("X-Forwarded-Proto") == "https" {
		scheme = "https"
	}
	return o.Scheme == scheme && o.Host == r.Host
}

func larpAllowed(ip string) bool {
	larpLimit.Lock()
	defer larpLimit.Unlock()
	now := time.Now()
	for k, entries := range larpLimit.attempts {
		n := 0
		for _, t := range entries {
			if now.Sub(t) < time.Minute {
				entries[n] = t
				n++
			}
		}
		if n == 0 {
			delete(larpLimit.attempts, k)
		} else {
			larpLimit.attempts[k] = entries[:n]
		}
	}
	if len(larpLimit.attempts) >= 1024 && len(larpLimit.attempts[ip]) == 0 {
		return false
	}
	if len(larpLimit.attempts[ip]) >= 8 {
		return false
	}
	larpLimit.attempts[ip] = append(larpLimit.attempts[ip], now)
	return true
}

func larpReply(w http.ResponseWriter, status int, message string) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(map[string]string{"message": message})
}

func larpCookie(w http.ResponseWriter, r *http.Request, token string, maxAge int) {
	http.SetCookie(w, &http.Cookie{Name: "auth", Value: token, Path: "/", HttpOnly: true, SameSite: http.SameSiteStrictMode, Secure: r.TLS != nil || r.Header.Get("X-Forwarded-Proto") == "https", MaxAge: maxAge})
}

func larpAuth(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		larpReply(w, 405, "POST required")
		return
	}
	if !larpSameOrigin(r) {
		larpReply(w, 403, "Origin rejected")
		return
	}
	action := r.URL.Path
	if action == "/api/larp/logout" {
		larpCookie(w, r, "", -1)
		larpReply(w, 200, "Signed out")
		return
	}
	if !larpAllowed(getIp(r)) {
		larpReply(w, 429, "Too many attempts. Try again in a minute.")
		return
	}
	select {
	case larpWorkers <- struct{}{}:
		defer func() { <-larpWorkers }()
	default:
		larpReply(w, 429, "Try again shortly")
		return
	}
	var form struct {
		Username string `json:"username"`
		Password string `json:"password"`
	}
	decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 2048))
	decoder.DisallowUnknownFields()
	if decoder.Decode(&form) != nil || !larpUser.MatchString(form.Username) || len(form.Password) < 8 || len(form.Password) > 72 {
		larpReply(w, 400, "Username: 3–16 letters/numbers. Password: 8–72 bytes.")
		return
	}
	var extra any
	if decoder.Decode(&extra) != io.EOF {
		larpReply(w, 400, "Invalid request")
		return
	}
	keyPEM, err := os.ReadFile("ynolarp-jwt-private.pem")
	if err != nil {
		larpReply(w, 503, "Account service unavailable")
		return
	}
	key, err := jwt.ParseEdPrivateKeyFromPEM(keyPEM)
	if err != nil {
		larpReply(w, 503, "Account service unavailable")
		return
	}
	var uuid, hash string
	var banned bool
	if action == "/api/larp/register" {
		var guestBanned int
		if err = db.QueryRowContext(r.Context(), "SELECT COUNT(*) FROM players WHERE ip = ? AND banned = 1", getIp(r)).Scan(&guestBanned); err != nil {
			larpReply(w, 500, "Database unavailable")
			return
		}
		if guestBanned > 0 {
			larpReply(w, 403, "Access denied")
			return
		}
		raw := make([]byte, 8)
		if _, err = rand.Read(raw); err != nil {
			larpReply(w, 500, "Unable to create account")
			return
		}
		uuid = hex.EncodeToString(raw)
		hashed, err := bcrypt.GenerateFromPassword([]byte(form.Password), bcrypt.DefaultCost)
		if err != nil {
			larpReply(w, 400, "Invalid password")
			return
		}
		tx, err := db.BeginTx(r.Context(), nil)
		if err != nil {
			larpReply(w, 500, "Database unavailable")
			return
		}
		defer tx.Rollback()
		if _, err = tx.ExecContext(r.Context(), "INSERT INTO players (uuid, ip) VALUES (?,NULL)", uuid); err != nil {
			larpReply(w, 500, "Unable to create player")
			return
		}
		if _, err = tx.ExecContext(r.Context(), "INSERT INTO accounts (uuid, user, pass, ip, badge, timestampLoggedIn) VALUES (?,?,?,?, 'null', NOW())", uuid, form.Username, string(hashed), getIp(r)); err != nil {
			larpReply(w, 409, "Username unavailable or account could not be created")
			return
		}
		if err = tx.Commit(); err != nil {
			larpReply(w, 500, "Unable to create account")
			return
		}
	} else {
		err = db.QueryRowContext(r.Context(), "SELECT a.uuid,a.pass,p.banned FROM accounts a JOIN players p ON p.uuid=a.uuid WHERE a.user=?", form.Username).Scan(&uuid, &hash, &banned)
		if err != nil || bcrypt.CompareHashAndPassword([]byte(hash), []byte(form.Password)) != nil {
			larpReply(w, 401, "Invalid username or password")
			return
		}
		if banned {
			larpReply(w, 403, "Access denied")
			return
		}
		if _, err = db.ExecContext(r.Context(), "UPDATE accounts SET timestampLoggedIn=NOW(),inactive=0 WHERE uuid=?", uuid); err != nil {
			larpReply(w, 500, "Database unavailable")
			return
		}
	}
	now := time.Now()
	const lifetime = 12 * time.Hour
	token := jwt.NewWithClaims(jwt.SigningMethodEdDSA, jwt.RegisteredClaims{Audience: jwt.ClaimStrings{"seiko"}, Subject: uuid + "/" + getIp(r), IssuedAt: jwt.NewNumericDate(now), ExpiresAt: jwt.NewNumericDate(now.Add(lifetime))})
	signed, err := token.SignedString(key)
	if err != nil {
		larpReply(w, 500, "Unable to start session")
		return
	}
	larpCookie(w, r, signed, int(lifetime/time.Second))
	larpReply(w, 200, "Signed in")
}

var larpSaveMu sync.Mutex

func larpSaveTag(data []byte) string {
	hash := sha256.Sum256(data)
	return `"` + hex.EncodeToString(hash[:]) + `"`
}

func larpSave(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	if r.Method != http.MethodGet && r.Method != http.MethodPut {
		larpReply(w, 405, "Method not allowed")
		return
	}
	if r.Method == http.MethodPut && !larpSameOrigin(r) {
		larpReply(w, 403, "Origin rejected")
		return
	}
	pd, err := getAuthenticatedPlayerData(r)
	if err != nil || !pd.Registered || pd.Banned || !larpID.MatchString(pd.Uuid) {
		larpReply(w, 401, "Sign in first")
		return
	}
	// Bind a save request to the account that opened the game. A login in another tab must not redirect an in-flight save.
	if expected := r.Header.Get("X-YNOLarp-Account"); expected != pd.Uuid {
		larpReply(w, 409, "Account changed. Reload the game.")
		return
	}
	slot, err := strconv.Atoi(r.URL.Query().Get("slot"))
	if err != nil || slot < 1 || slot > 15 {
		larpReply(w, 400, "Invalid slot")
		return
	}
	name := "Save" + strconv.Itoa(100 + slot)[1:] + ".lsd"
	dir := filepath.Join("saves", "ynolarp-slots", pd.Uuid)
	path := filepath.Join(dir, name)
	if r.Method == http.MethodGet {
		data, err := os.ReadFile(path)
		if errors.Is(err, os.ErrNotExist) {
			larpReply(w, 404, "Empty backup slot")
			return
		}
		if err != nil {
			larpReply(w, 500, "Cannot read backup")
			return
		}
		w.Header().Set("ETag", larpSaveTag(data))
		w.Header().Set("Content-Type", "application/octet-stream")
		w.Header().Set("X-Content-Type-Options", "nosniff")
		w.Header().Set("Content-Disposition", `attachment; filename="`+name+`"`)
		_, _ = w.Write(data)
		return
	}
	if !larpAllowed("save:" + pd.Uuid) {
		larpReply(w, 429, "Too many uploads. Try again in a minute.")
		return
	}
	data, err := io.ReadAll(http.MaxBytesReader(w, r.Body, 2<<20))
	if err != nil || !bytes.HasPrefix(data, []byte("\x0bLcfSaveData")) {
		larpReply(w, 400, "Expected an RPG Maker .lsd save, maximum 2 MiB")
		return
	}
	// Serialize revision checks and atomic replacements. Never silently overwrite a newer save.
	larpSaveMu.Lock()
	defer larpSaveMu.Unlock()
	current, readErr := os.ReadFile(path)
	exists := readErr == nil
	if readErr != nil && !errors.Is(readErr, os.ErrNotExist) {
		larpReply(w, 500, "Cannot read current save")
		return
	}
	if exists && bytes.Equal(current, data) {
		w.Header().Set("ETag", larpSaveTag(current))
		larpReply(w, 200, "Already saved")
		return
	}
	if (exists && r.Header.Get("If-Match") != larpSaveTag(current)) || (!exists && r.Header.Get("If-None-Match") != "*") {
		larpReply(w, 412, "Save changed in another session")
		return
	}
	if err = os.MkdirAll(dir, 0700); err != nil {
		larpReply(w, 500, "Cannot create backup folder")
		return
	}
	f, err := os.CreateTemp(dir, ".upload-")
	if err != nil {
		larpReply(w, 500, "Cannot create backup")
		return
	}
	defer os.Remove(f.Name())
	_, err = f.Write(data)
	closeErr := f.Close()
	if err != nil || closeErr != nil {
		larpReply(w, 500, "Cannot write backup")
		return
	}
	if err = os.Rename(f.Name(), path); err != nil {
		larpReply(w, 500, "Cannot save backup")
		return
	}
	w.Header().Set("ETag", larpSaveTag(data))
	larpReply(w, 200, "Backup stored")
}

func init() {
	http.HandleFunc("/api/larp/register", larpAuth)
	http.HandleFunc("/api/larp/login", larpAuth)
	http.HandleFunc("/api/larp/logout", larpAuth)
	http.HandleFunc("/api/larp/save", larpSave)
}
