# Snowball leaderboard

[View the public standings](https://snowball-scoreboard.landslidedefeater.chatgpt.site/) or read [how to share and remove scores](../Snowball-Guide.md#sharing-a-score).

## Source

* [Game client](../work/Snowball/src/leaderboard.gd) and [results and standings UI](../work/Snowball/src/standings_view.gd) in Godot 4.8.
* [Worker](worker/scores.ts) for the API and [D1 migration](drizzle/0000_standings.sql) for the shared table. The game can run entirely offline.
* [Browser standings](app/page.tsx) and [hosted entry point](worker/index.ts) for the Vinext site. The hosted project supplies its own build environment and binds D1 as `DB`. The banner at `/cover.png` is [the download page art](../docs/downloads/images/snowball.png).

## Local verification

With Node 24 and Wrangler 4 on the path, run the following from this directory. The local Worker serves the score API alone.

```sh
node --test tests/cards.mjs
wrangler d1 migrations apply standings --local
wrangler dev --local --ip 127.0.0.1 --port 8792
```

In another terminal, run `node tests/board.mjs` from this directory. The integration test uses a disposable local database and removes its test rows. To try the in-game flow with a graphical display, run the following from the repository root.

```sh
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --path work/Snowball --audio-driver Dummy --script ../qa/leaderboard.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/locker.gd
```

The tests use loopback. Keep the local preview separate from public standings. For a fork, deploy your own Worker with a D1 binding and migration, set the allowed web origin in `worker/scores.ts`, change `URL` in the game client and rebuild the game. Use HTTPS for a hosted board. The local Wrangler configuration contains a placeholder database ID.

## Rank and privacy rules

The board reads standings on demand. If the device has a confirmed entry for the selected mode, the locker also reads the public mode and overall standings to update rewards when playing, opening the locker or refreshing scores. These reads use only mode and page parameters. Matching and keepsake history stay on the device. Posting requires a finished game and an explicit confirmation. `GET /api/scores?mode=all&page=0` returns up to six scores with ranks. Modes are `all`, `normal` and `hard`. Each list sorts by highest total first and older entry ID first for ties. Equal totals share a rank even across pages.

`POST /api/scores` accepts a JSON body with a plain text content type. The service validates the name, checks legal rack totals and bonus throws, and recomputes the score from all ten frames. It uses the reported difficulty and rolls. This is a casual leaderboard without accounts or verified game replays.

Each name and mode in the local save gets a separate random editing key. The database retains the key digest, public entry ID, name, mode and best submitted score. Higher scores replace lower ones in that slot. A removal request uses the same editing key. Clearing local data loses that key. Keep game saves and request bodies private. The public list contains no editing keys or digests.

The API uses a short in-memory burst limit per Worker instance. It stores no IP address or roll history in the standings database. The hosting service may separately process request metadata.
