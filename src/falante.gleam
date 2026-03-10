//// Falante: anonymous Reddit clone. SSR with Lustre + HTMX, backend Wisp, DB XTDB.
import envoy
import falante/handler
import falante/xtdb_repo
import gleam/erlang/process
import gleam/io
import gleam/result
import mist
import wisp/wisp_mist

pub fn main() -> Nil {
  let secret_key_base =
    envoy.get("SECRET_KEY_BASE")
    |> result.unwrap("dev-secret-key-base-change-in-production")

  case xtdb_repo.connect() {
    Ok(conn) -> {
      let handle = fn(req) { handler.handle_request(req, conn) }
      let assert Ok(_) =
        handle
        |> wisp_mist.handler(secret_key_base)
        |> mist.new
        |> mist.port(8000)
        |> mist.start
      process.sleep_forever()
    }
    Error(_) -> {
      io.println("Failed to connect to XTDB. Is it running? (e.g. docker compose up -d)")
      process.sleep_forever()
    }
  }
}
