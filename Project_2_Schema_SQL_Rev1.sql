CREATE TABLE post_topic 
(
    id SERIAL PRIMARY KEY,
    topic_name VARCHAR(30) UNIQUE NOT NULL,
    topic_desc VARCHAR(500),
    CONSTRAINT "topic_name_not_missing" CHECK (LENGTH(TRIM(topic_name)) > 0)
);

/* make searching by id and topic_name faster */
CREATE INDEX "topic_search_by_id" ON post_topic (id);
CREATE INDEX "topic_search_by_name" ON post_topic (topic_name);

CREATE TABLE users
(
    id SERIAL PRIMARY KEY,
    username VARCHAR(25) UNIQUE NOT NULL,
    last_login TIMESTAMP,
    CONSTRAINT "username_not_missing" CHECK (LENGTH(TRIM(username)) > 0)
);

CREATE TABLE post_info
(
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    topic_id INTEGER NOT NULL REFERENCES post_topic(id) ON DELETE CASCADE,
    title VARCHAR(100) NOT NULL,
    "url" VARCHAR(400),
    content TEXT,
    post_date TIMESTAMP,
    CONSTRAINT "post_title_not_missing" CHECK (LENGTH(TRIM(title)) > 0),
    CONSTRAINT "content_not_missing" CHECK (content IS NULL OR LENGTH(TRIM(content)) > 0),
    CONSTRAINT "check_text/url" CHECK ((("url") IS NULL AND (content) IS NOT NULL) 
    OR (("url") IS NOT NULL AND (content) IS NULL))
);

/* make searching by topic_id and user_id faster */
CREATE INDEX "username_search_by_post" ON post_info (user_id);

CREATE TABLE votes
(
    id SERIAL PRIMARY KEY,
    vote INTEGER NOT NULL,
    user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    post_id INTEGER NOT NULL REFERENCES post_info(id) ON DELETE CASCADE,
    CONSTRAINT "voting_change" CHECK (vote = 1 OR vote = -1),
    CONSTRAINT "one_vote_only" UNIQUE (post_id, user_id)
);

CREATE TABLE comments
(
    id SERIAL PRIMARY KEY,
    comment_text TEXT NOT NULL,
    create_date TIMESTAMP,
    user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    post_id INTEGER NOT NULL REFERENCES post_info(id) ON DELETE CASCADE,
    parent_com_id INTEGER REFERENCES comments(id) ON DELETE CASCADE,
    CONSTRAINT "comment_text_not_missing" CHECK (LENGTH(TRIM(comment_text)) > 0)
);


DROP TABLE IF EXISTS 
  "post_topic",
  "users",
  "post_info",
  "votes",
  "comments";