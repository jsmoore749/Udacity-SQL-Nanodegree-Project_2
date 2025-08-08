
/* Insert usernames from bad_posts and bad_comments into users.username */

INSERT INTO users (username) 
    SELECT DISTINCT username FROM bad_posts
    UNION
    SELECT DISTINCT username FROM bad_comments
    UNION
    SELECT DISTINCT regexp_split_to_table(upvotes, ',') FROM bad_posts
    UNION
    SELECT DISTINCT regexp_split_to_table(downvotes, ',') FROM bad_posts;

/* Insert topic name from bad_posts into post_topic.topic_name */
INSERT INTO post_topic (topic_name)
    SELECT DISTINCT topic
    FROM bad_posts;

/* Insert post info into new post_info table */
INSERT INTO post_info (user_id, topic_id, title, "url", content)
    SELECT
        users.id,
        post_topic.id,
        LEFT(bad_posts.title, 100),
        bad_posts.url,
        bad_posts.text_content
        FROM bad_posts
        JOIN users ON users.username = bad_posts.username
        JOIN post_topic ON post_topic.topic_name = bad_posts.topic
        WHERE 
            (bad_posts.url IS NOT NULL AND bad_posts.text_content IS NULL)
            OR
            (bad_posts.url IS NULL AND bad_posts.text_content IS NOT NULL);

/* Insert user_id, post_id and comment_text into comments table. */
INSERT INTO comments (user_id, post_id, comment_text)
    SELECT 
        users.id,
        post_info.id,
        bad_comments.text_content
        FROM bad_comments
        JOIN users ON users.username = bad_comments.username
        JOIN post_info ON post_info.id = bad_comments.post_id;

/* Insert upvote values with users.id and post_id into votes table */
INSERT INTO votes (user_id, post_id, vote)
    SELECT
        users.id,
        uv.id,
        1 AS "vote+1"
        FROM (SELECT id, REGEXP_SPLIT_TO_TABLE(upvotes, ',')
        AS users_upvote FROM bad_posts) uv
        JOIN users ON users.username = uv.users_upvote;

/* Insert downvote values with users.id and post_id into votes table */
INSERT INTO votes (user_id, post_id, vote)
    SELECT 
        users.id,
        dv.id,
        -1 AS "vote-1"
        FROM (SELECT id, REGEXP_SPLIT_TO_TABLE(downvotes, ',')
        AS users_downvote FROM bad_posts) dv
        JOIN users ON users.username = dv.users_downvote;