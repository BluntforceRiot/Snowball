import app from "vinext/server/fetch-handler";
import { serveScores } from "./scores";

export default {
  async fetch(request: Request, env: {DB:D1Database}, ctx:ExecutionContext) {
    if (new URL(request.url).pathname === "/api/scores") return serveScores(request,env.DB);
    return app.fetch(request,env,ctx);
  }
};
