CREATE TABLE standings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  owner TEXT NOT NULL,
  name TEXT NOT NULL CHECK(length(name) BETWEEN 1 AND 12),
  mode TEXT NOT NULL CHECK(mode IN ('normal','hard')),
  score INTEGER NOT NULL CHECK(score BETWEEN 0 AND 300),
  UNIQUE(owner, mode)
);
--> statement-breakpoint
CREATE INDEX per_mode ON standings(mode,score DESC,id);
--> statement-breakpoint
CREATE INDEX overall ON standings(score DESC,id);
