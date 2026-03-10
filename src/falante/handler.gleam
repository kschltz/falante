//// Request routing and response building. Returns full HTML or HTMX partials.
import falante/domain
import falante/views/home
import falante/views/layout
import falante/views/post_show
import falante/views/posts
import falante/views/subreddits
import falante/xtdb_repo
import gleam/http
import gleam/http/request
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import lustre/element
import lustre/element/html
import wisp

pub fn handle_request(req: wisp.Request, conn: xtdb_repo.Connection) -> wisp.Response {
  let segments = wisp.path_segments(req)
  let method = req.method
  let is_htmx = request.get_header(req, "hx-request") |> result.is_ok

  let session = ensure_session()

  case method, segments {
    http.Get, [] -> home_response(conn, is_htmx)

    // Subreddits
    http.Get, ["r"] -> subreddits_index(conn, is_htmx)
    http.Get, ["subreddits", "new"] -> subreddits_new(is_htmx)
    http.Post, ["subreddits"] -> subreddits_create(req, conn, is_htmx)

    // Posts in a subreddit (also increments subreddit view count)
    http.Get, ["r", slug] -> posts_index(conn, slug, is_htmx)
    http.Get, ["r", slug, "new"] -> posts_new(conn, slug, is_htmx)
    http.Post, ["r", slug, "posts"] ->
      posts_create(req, conn, slug, session)

    // Single post + comments
    http.Get, ["r", slug, post_id] ->
      post_show_response(conn, slug, post_id, is_htmx)
    http.Post, ["r", slug, post_id, "comments"] ->
      comments_create(req, conn, slug, post_id, session)

    // Existing HTMX demo
    http.Get, ["api", "hello"] -> partial_hello()
    _, _ -> wisp.not_found()
  }
}

fn home_response(conn: xtdb_repo.Connection, is_htmx: Bool) -> wisp.Response {
  let subreddits = xtdb_repo.list_subreddits(conn) |> result.unwrap([])
  let content = home.view(subreddits)

  let html_string =
    case is_htmx {
      True -> element.to_string(content)
      False -> {
        let doc = layout.layout(content)
        element.to_document_string(doc)
      }
    }

  wisp.ok()
  |> wisp.html_body(html_string)
}

fn partial_hello() -> wisp.Response {
  let fragment =
    html.div([], [html.p([], [html.text("Hello from HTMX partial!")])])
  wisp.ok()
  |> wisp.html_body(element.to_string(fragment))
}

fn subreddits_index(conn: xtdb_repo.Connection, is_htmx: Bool) -> wisp.Response {
  let subs = xtdb_repo.list_subreddits(conn) |> result.unwrap([])
  let content = subreddits.index(subs)
  render_html(content, is_htmx)
}

fn subreddits_new(is_htmx: Bool) -> wisp.Response {
  let content = subreddits.new_form()
  render_html(content, is_htmx)
}

fn subreddits_create(
  req: wisp.Request,
  conn: xtdb_repo.Connection,
  is_htmx: Bool,
) -> wisp.Response {
  use form <- wisp.require_form(req)
  let name = find_field(form, "name") |> result.unwrap("")
  let slug = find_field(form, "slug") |> result.unwrap("")
  let description = find_field(form, "description") |> result.unwrap("")

  case name, slug {
    "", _ -> wisp.bad_request("Name is required")
    _, "" -> wisp.bad_request("Slug is required")
    _, _ -> {
      case xtdb_repo.create_subreddit(conn, name, slug, description) {
        Ok(_) -> wisp.redirect(to: "/r/" <> slug)
        Error(_) -> wisp.internal_server_error()
      }
    }
  }
}

fn posts_index(
  conn: xtdb_repo.Connection,
  slug: String,
  is_htmx: Bool,
) -> wisp.Response {
  case xtdb_repo.increment_subreddit_views(conn, slug) {
    Ok(option.Some(sub)) -> {
      let posts =
        xtdb_repo.list_posts_for_subreddit(conn, sub.id) |> result.unwrap([])
      let content = posts.index(sub, posts)
      render_html(content, is_htmx)
    }
    Ok(option.None) -> wisp.not_found()
    Error(_) -> wisp.internal_server_error()
  }
}

fn posts_new(
  conn: xtdb_repo.Connection,
  slug: String,
  is_htmx: Bool,
) -> wisp.Response {
  case xtdb_repo.get_subreddit_by_slug(conn, slug) {
    Ok(option.Some(sub)) ->
      posts.new_form(sub) |> render_html(is_htmx)
    Ok(option.None) -> wisp.not_found()
    Error(_) -> wisp.internal_server_error()
  }
}

fn posts_create(
  req: wisp.Request,
  conn: xtdb_repo.Connection,
  slug: String,
  session: domain.Session,
) -> wisp.Response {
  use form <- wisp.require_form(req)
  let title = find_field(form, "title") |> result.unwrap("")
  let body = find_field(form, "body") |> result.unwrap("")

  case xtdb_repo.get_subreddit_by_slug(conn, slug) {
    Ok(option.Some(sub)) ->
      case title, body {
        "", _ -> wisp.bad_request("Title is required")
        _, "" -> wisp.bad_request("Body is required")
        _, _ -> {
          case
            xtdb_repo.create_post(
              conn,
              sub.id,
              session.id,
              title,
              body,
            )
          {
            Ok(post) -> wisp.redirect(to: "/r/" <> slug <> "/" <> post.id)
            Error(_) -> wisp.internal_server_error()
          }
        }
      }
    Ok(option.None) -> wisp.not_found()
    Error(_) -> wisp.internal_server_error()
  }
}

fn post_show_response(
  conn: xtdb_repo.Connection,
  slug: String,
  post_id: String,
  is_htmx: Bool,
) -> wisp.Response {
  case xtdb_repo.get_subreddit_by_slug(conn, slug) {
    Ok(option.Some(sub)) ->
      case xtdb_repo.get_post(conn, post_id) {
        Ok(option.Some(post)) -> {
          let comments =
            xtdb_repo.list_comments_for_post(conn, post.id) |> result.unwrap(
              [],
            )
          let content = post_show.show(sub, post, comments)
          render_html(content, is_htmx)
        }
        Ok(option.None) -> wisp.not_found()
        Error(_) -> wisp.internal_server_error()
      }
    Ok(option.None) -> wisp.not_found()
    Error(_) -> wisp.internal_server_error()
  }
}

fn comments_create(
  req: wisp.Request,
  conn: xtdb_repo.Connection,
  slug: String,
  post_id: String,
  session: domain.Session,
) -> wisp.Response {
  use form <- wisp.require_form(req)
  let body = find_field(form, "body") |> result.unwrap("")

  let trimmed = string.trim(body)
  let too_long = string.length(trimmed) > 254

  case trimmed, too_long {
    "", _ -> wisp.bad_request("Comment body is required")
    _, True -> wisp.bad_request("Comment body must be at most 254 characters")
    _, False -> {
      case xtdb_repo.create_comment(
        conn,
        post_id,
        option.None,
        session.id,
        trimmed,
      ) {
        Ok(_) -> wisp.redirect(to: "/r/" <> slug <> "/" <> post_id)
        Error(_) -> wisp.internal_server_error()
      }
    }
  }
}

fn ensure_session() -> domain.Session {
  domain.Session(
    id: wisp.random_string(32),
    alias: "Anonymous",
    created_at: "now",
  )
}

fn render_html(
  content: element.Element(Nil),
  is_htmx: Bool,
) -> wisp.Response {
  let html_string =
    case is_htmx {
      True -> element.to_string(content)
      False -> {
        let doc = layout.layout(content)
        element.to_document_string(doc)
      }
    }

  wisp.ok()
  |> wisp.html_body(html_string)
}

fn find_field(form: wisp.FormData, key: String) -> Result(String, Nil) {
  case list.key_find(form.values, key) {
    Ok(v) -> Ok(v)
    Error(Nil) -> Error(Nil)
  }
}
