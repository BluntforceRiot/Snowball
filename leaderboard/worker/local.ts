// For exercising the API locally without the hosted web frontend.
import { serveScores } from "./scores";

export default {
  fetch(request: Request, env: { DB: D1Database }) {
    if (new URL(request.url).pathname === "/api/scores") return serveScores(request,env.DB);
    return new Response("Open /api/scores to read the local standings.", {status:404});
  }
};
