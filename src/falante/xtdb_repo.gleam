//// XTDB repository implementation via Postgres wire protocol (postgleam).
//// All tables use _id as primary key per XTDB convention.
import falante/domain
import gleam/int
import gleam/option
import gleam/result
import gleam/string
import envoy
import postgleam
import postgleam/config
import postgleam/decode
import postgleam/error
import wisp

pub type Connection =
  postgleam.Connection

/// Connect to XTDB (Postgres wire). Uses env DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD or defaults for local.
pub fn connect() -> Result(Connection, error.Error) {
  let host = envoy.get("DB_HOST") |> result.unwrap("localhost")
  let port_str = envoy.get("DB_PORT") |> result.unwrap("5432")
  let port = result.unwrap(parse_port(port_str), 5432)
  let database = envoy.get("DB_NAME") |> result.unwrap("xtdb")
  let username = envoy.get("DB_USER") |> result.unwrap("xtdb")
  let password = envoy.get("DB_PASSWORD") |> result.unwrap("")

  config.default()
  |> config.host(host)
  |> config.port(port)
  |> config.database(database)
  |> config.username(username)
  |> config.password(password)
  |> postgleam.connect
}

fn parse_port(s: String) -> Result(Int, Nil) {
  case int.parse(s) {
    Ok(n) if n >= 0 && n <= 65535 -> Ok(n)
    _ -> Error(Nil)
  }
}

fn subreddit_decoder() {
  use id <- decode.element(0, decode.text)
  use name <- decode.element(1, decode.text)
  use slug <- decode.element(2, decode.text)
  use description <- decode.element(3, decode.text)
  use created_at <- decode.element(4, decode.text)
   use views <- decode.element(5, decode.int)
  decode.success(domain.Subreddit(
    id: id,
    name: name,
    slug: slug,
    description: description,
    created_at: created_at,
    views: views,
  ))
}

/// List all subreddits. Returns empty list if table does not exist yet (XTDB creates on first INSERT).
pub fn list_subreddits(conn: Connection) -> Result(List(domain.Subreddit), error.Error) {
  let sql =
    "SELECT _id, name, slug, description, created_at, coalesce(views, 0) FROM subreddits"
  case postgleam.query_with(conn, sql, [], subreddit_decoder()) {
    Ok(res) -> Ok(res.rows)
    Error(_) -> Ok([])
  }
}

pub fn create_subreddit(
  conn: Connection,
  name: String,
  slug: String,
  description: String,
) -> Result(domain.Subreddit, error.Error) {
  let id = wisp.random_string(16)
  let created_at = timestamp_now()
  let views = 0
  let sql =
    "INSERT INTO subreddits (_id, name, slug, description, created_at, views) VALUES ("
    <> sql_quote(id)
    <> ", "
    <> sql_quote(name)
    <> ", "
    <> sql_quote(slug)
    <> ", "
    <> sql_quote(description)
    <> ", "
    <> sql_quote(created_at)
    <> ", "
    <> int.to_string(views)
    <> ")"

  case postgleam.query(conn, sql, []) {
    Ok(_) ->
      Ok(domain.Subreddit(
        id: id,
        name: name,
        slug: slug,
        description: description,
        created_at: created_at,
        views: views,
      ))
    Error(e) -> Error(e)
  }
}

pub fn get_subreddit_by_slug(
  conn: Connection,
  slug: String,
) -> Result(option.Option(domain.Subreddit), error.Error) {
  let sql =
    "SELECT _id, name, slug, description, created_at, coalesce(views, 0) FROM subreddits WHERE slug = "
    <> sql_quote(slug)
  case postgleam.query_with(conn, sql, [], subreddit_decoder()) {
    Ok(res) ->
      case res.rows {
        [first, ..] -> Ok(option.Some(first))
        [] -> Ok(option.None)
      }
    Error(e) -> Error(e)
  }
}

/// Get session by id, or create one with a new random alias. Returns the session (existing or new).
pub fn get_or_create_session(conn: Connection, session_id: String) -> Result(domain.Session, error.Error) {
  case get_session(conn, session_id) {
    Ok(option.Some(s)) -> Ok(s)
    Ok(option.None) -> create_session(conn, session_id)
    Error(e) -> Error(e)
  }
}

fn session_decoder() {
  use id <- decode.element(0, decode.text)
  use alias <- decode.element(1, decode.text)
  use created_at <- decode.element(2, decode.text)
  decode.success(domain.Session(id: id, alias: alias, created_at: created_at))
}

fn get_session(conn: Connection, session_id: String) -> Result(option.Option(domain.Session), error.Error) {
  let sql =
    "SELECT _id, alias, created_at FROM sessions WHERE _id = "
    <> sql_quote(session_id)
  case postgleam.query_with(conn, sql, [], session_decoder()) {
    Ok(res) ->
      case res.rows {
        [first, ..] -> Ok(option.Some(first))
        [] -> Ok(option.None)
      }
    Error(_) ->
      Ok(option.None)
  }
}

fn create_session(conn: Connection, session_id: String) -> Result(domain.Session, error.Error) {
  let alias = random_alias()
  let created_at = timestamp_now()
  let sql =
    "INSERT INTO sessions (_id, alias, created_at) VALUES ("
    <> sql_quote(session_id)
    <> ", "
    <> sql_quote(alias)
    <> ", "
    <> sql_quote(created_at)
    <> ")"
  case postgleam.query(conn, sql, []) {
    Ok(_) -> Ok(domain.Session(id: session_id, alias: alias, created_at: created_at))
    Error(e) -> Error(e)
  }
}

fn random_alias() -> String {
  "Anonymous_" <> wisp.random_string(8)
}

fn timestamp_now() -> String {
  "now"
}

fn post_decoder() {
  use id <- decode.element(0, decode.text)
  use subreddit_id <- decode.element(1, decode.text)
  use author_session_id <- decode.element(2, decode.text)
  use title <- decode.element(3, decode.text)
  use body <- decode.element(4, decode.text)
  use created_at <- decode.element(5, decode.text)
  use score <- decode.element(6, decode.int)
  decode.success(domain.Post(
    id: id,
    subreddit_id: subreddit_id,
    author_session_id: author_session_id,
    title: title,
    body: body,
    created_at: created_at,
    score: score,
  ))
}

fn comment_decoder() {
  use id <- decode.element(0, decode.text)
  use post_id <- decode.element(1, decode.text)
  use parent_id_raw <- decode.element(2, decode.text)
  use author_session_id <- decode.element(3, decode.text)
  use body <- decode.element(4, decode.text)
  use created_at <- decode.element(5, decode.text)
  use score <- decode.element(6, decode.int)

  let parent_id =
    case parent_id_raw {
      "" -> option.None
      other -> option.Some(other)
    }

  decode.success(domain.Comment(
    id: id,
    post_id: post_id,
    parent_id: parent_id,
    author_session_id: author_session_id,
    body: body,
    created_at: created_at,
    score: score,
  ))
}

pub fn list_posts_for_subreddit(
  conn: Connection,
  subreddit_id: String,
) -> Result(List(domain.Post), error.Error) {
  let sql =
    "SELECT _id, subreddit_id, author_session_id, title, body, created_at, score FROM posts WHERE subreddit_id = "
    <> sql_quote(subreddit_id)
    <> " ORDER BY created_at DESC"
  case postgleam.query_with(conn, sql, [], post_decoder()) {
    Ok(res) -> Ok(res.rows)
    Error(e) -> Error(e)
  }
}

pub fn create_post(
  conn: Connection,
  subreddit_id: String,
  author_session_id: String,
  title: String,
  body: String,
) -> Result(domain.Post, error.Error) {
  let id = wisp.random_string(16)
  let created_at = timestamp_now()
  let score = 0
  let sql =
    "INSERT INTO posts (_id, subreddit_id, author_session_id, title, body, created_at, score) VALUES ("
    <> sql_quote(id)
    <> ", "
    <> sql_quote(subreddit_id)
    <> ", "
    <> sql_quote(author_session_id)
    <> ", "
    <> sql_quote(title)
    <> ", "
    <> sql_quote(body)
    <> ", "
    <> sql_quote(created_at)
    <> ", "
    <> int.to_string(score)
    <> ")"

  case postgleam.query(conn, sql, []) {
    Ok(_) ->
      Ok(domain.Post(
        id: id,
        subreddit_id: subreddit_id,
        author_session_id: author_session_id,
        title: title,
        body: body,
        created_at: created_at,
        score: score,
      ))
    Error(e) -> Error(e)
  }
}

pub fn get_post(
  conn: Connection,
  post_id: String,
) -> Result(option.Option(domain.Post), error.Error) {
  let sql =
    "SELECT _id, subreddit_id, author_session_id, title, body, created_at, score FROM posts WHERE _id = "
    <> sql_quote(post_id)
  case postgleam.query_with(conn, sql, [], post_decoder()) {
    Ok(res) ->
      case res.rows {
        [first, ..] -> Ok(option.Some(first))
        [] -> Ok(option.None)
      }
    Error(e) -> Error(e)
  }
}

pub fn update_post_score(
  conn: Connection,
  post_id: String,
  delta: Int,
) -> Result(option.Option(domain.Post), error.Error) {
  let sql =
    "UPDATE posts SET score = score + "
    <> int.to_string(delta)
    <> " WHERE _id = "
    <> sql_quote(post_id)
  let _ = postgleam.query(conn, sql, [])

  get_post(conn, post_id)
}

pub fn increment_subreddit_views(
  conn: Connection,
  slug: String,
) -> Result(option.Option(domain.Subreddit), error.Error) {
  let sql =
    "UPDATE subreddits SET views = coalesce(views, 0) + 1 WHERE slug = "
    <> sql_quote(slug)
  let _ = postgleam.query(conn, sql, [])

  get_subreddit_by_slug(conn, slug)
}

pub fn list_comments_for_post(
  conn: Connection,
  post_id: String,
) -> Result(List(domain.Comment), error.Error) {
  let sql =
    "SELECT _id, post_id, parent_id, author_session_id, body, created_at, score FROM comments WHERE post_id = "
    <> sql_quote(post_id)
    <> " ORDER BY created_at ASC"
  case postgleam.query_with(conn, sql, [], comment_decoder()) {
    Ok(res) -> Ok(res.rows)
    Error(e) -> Error(e)
  }
}

pub fn create_comment(
  conn: Connection,
  post_id: String,
  parent_id: option.Option(String),
  author_session_id: String,
  body: String,
) -> Result(domain.Comment, error.Error) {
  let id = wisp.random_string(16)
  let created_at = timestamp_now()
  let score = 0
  let parent_id_text =
    case parent_id {
      option.Some(pid) -> pid
      option.None -> ""
    }

  let sql =
    "INSERT INTO comments (_id, post_id, parent_id, author_session_id, body, created_at, score) VALUES ("
    <> sql_quote(id)
    <> ", "
    <> sql_quote(post_id)
    <> ", "
    <> sql_quote(parent_id_text)
    <> ", "
    <> sql_quote(author_session_id)
    <> ", "
    <> sql_quote(body)
    <> ", "
    <> sql_quote(created_at)
    <> ", "
    <> int.to_string(score)
    <> ")"

  case postgleam.query(conn, sql, []) {
    Ok(_) ->
      Ok(domain.Comment(
        id: id,
        post_id: post_id,
        parent_id: parent_id,
        author_session_id: author_session_id,
        body: body,
        created_at: created_at,
        score: score,
      ))
    Error(e) -> Error(e)
  }
}

fn sql_quote(value: String) -> String {
  let escaped = string.replace(value, "'", "''")
  "'" <> escaped <> "'"
}
