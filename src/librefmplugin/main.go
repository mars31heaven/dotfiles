package main

import (
	"crypto/md5"
	"encoding/hex"
	"net/url"
	"sort"
	"strconv"
	"strings"

	"github.com/extism/go-pdk"
	"github.com/navidrome/navidrome/plugins/pdk/go/host"
	"github.com/navidrome/navidrome/plugins/pdk/go/scrobbler"
)

const endpoint = "https://libre.fm/2.0/"

// Libre.fm error codes worth retrying: 11 service offline, 16 temporary error, 29 rate limit.
var transient = map[string]bool{"11": true, "16": true, "29": true}

type librefm struct{}

func init() { scrobbler.Register(&librefm{}) }

func main() {}

func logf(msg string) { pdk.Log(pdk.LogInfo, "librefm: "+msg) }

// Plugin config keys (set in the Navidrome plugin page): api_key, api_secret, session_key
func creds(user string) (apiKey, secret, sk string, ok bool) {
	apiKey, _ = pdk.GetConfig("api_key")
	secret, _ = pdk.GetConfig("api_secret")
	sk, _ = pdk.GetConfig("session_key")
	ok = apiKey != "" && secret != "" && sk != ""
	logf("creds user=" + user + " ok=" + strconv.FormatBool(ok))
	return
}

func sign(p map[string]string, secret string) string {
	keys := make([]string, 0, len(p))
	for k := range p {
		if k == "api_sig" || k == "format" {
			continue
		}
		keys = append(keys, k)
	}
	sort.Strings(keys)
	var b strings.Builder
	for _, k := range keys {
		b.WriteString(k)
		b.WriteString(p[k])
	}
	b.WriteString(secret)
	sum := md5.Sum([]byte(b.String()))
	return hex.EncodeToString(sum[:])
}

func errCode(body string) string {
	const marker = `<error code="`
	i := strings.Index(body, marker)
	if i < 0 {
		return ""
	}
	rest := body[i+len(marker):]
	if j := strings.Index(rest, `"`); j > 0 {
		return rest[:j]
	}
	return ""
}

func call(params map[string]string, secret string) error {
	params["api_sig"] = sign(params, secret)
	form := url.Values{}
	for k, v := range params {
		form.Set(k, v)
	}
	resp, err := host.HTTPSend(host.HTTPRequest{
		Method:  "POST",
		URL:     endpoint,
		Headers: map[string]string{"Content-Type": "application/x-www-form-urlencoded"},
		Body:    []byte(form.Encode()),
	})
	if err != nil {
		logf("http error: " + err.Error())
		return scrobbler.ScrobblerErrorRetryLater
	}
	body := string(resp.Body)
	logf("method=" + params["method"] + " status=" + strconv.Itoa(int(resp.StatusCode)) + " body=" + body)
	switch {
	case resp.StatusCode >= 500 || resp.StatusCode == 429:
		return scrobbler.ScrobblerErrorRetryLater
	case strings.Contains(body, `status="failed"`):
		code := errCode(body)
		if code == "9" {
			return scrobbler.ScrobblerErrorNotAuthorized
		}
		if transient[code] {
			return scrobbler.ScrobblerErrorRetryLater
		}
		return scrobbler.ScrobblerErrorUnrecoverable
	case resp.StatusCode >= 400:
		return scrobbler.ScrobblerErrorUnrecoverable
	case strings.Contains(body, `code="91"`):
		return nil // already scrobbled: the earlier attempt succeeded
	case strings.Contains(body, `ignored="1"`):
		return scrobbler.ScrobblerErrorUnrecoverable
	}
	return nil
}

func (s *librefm) IsAuthorized(req scrobbler.IsAuthorizedRequest) (bool, error) {
	_, _, _, ok := creds(req.Username)
	return ok, nil
}

func (s *librefm) NowPlaying(req scrobbler.NowPlayingRequest) error {
	apiKey, secret, sk, ok := creds(req.Username)
	if !ok {
		return nil
	}
	logf("nowplaying " + req.Track.Artist + " - " + req.Track.Title)
	p := map[string]string{
		"method":  "track.updateNowPlaying",
		"artist":  req.Track.Artist,
		"track":   req.Track.Title,
		"api_key": apiKey,
		"sk":      sk,
	}
	if req.Track.Album != "" {
		p["album"] = req.Track.Album
	}
	if req.Track.Duration > 0 {
		p["duration"] = strconv.Itoa(int(req.Track.Duration))
	}
	_ = call(p, secret) // best effort; a late "now playing" has no value
	return nil
}

func (s *librefm) Scrobble(req scrobbler.ScrobbleRequest) error {
	apiKey, secret, sk, ok := creds(req.Username)
	if !ok {
		return scrobbler.ScrobblerErrorNotAuthorized
	}
	logf("scrobble " + req.Track.Artist + " - " + req.Track.Title)
	p := map[string]string{
		"method":    "track.scrobble",
		"artist":    req.Track.Artist,
		"track":     req.Track.Title,
		"timestamp": strconv.FormatInt(int64(req.Timestamp), 10),
		"api_key":   apiKey,
		"sk":        sk,
	}
	if req.Track.Album != "" {
		p["album"] = req.Track.Album
	}
	if req.Track.Duration > 0 {
		p["duration"] = strconv.Itoa(int(req.Track.Duration))
	}
	return call(p, secret)
}

func (s *librefm) PlaybackReport(req scrobbler.PlaybackReportRequest) error {
	return nil
}
