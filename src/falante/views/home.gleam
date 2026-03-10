//// Home page view: list of subreddits / recent posts placeholder.
import falante/domain
import gleam/int
import gleam/list
import hx
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn view(subreddits: List(domain.Subreddit)) -> element.Element(Nil) {
  html.div(
    [attribute.class("space-y-4")],
    [
      html.h1(
        [attribute.class("text-4xl font-black tracking-tight text-pulpRed")],
        [html.text("Falante")],
      ),
      html.p(
        [
          attribute.class(
            "mt-1 text-sm uppercase tracking-[.25em] text-zinc-900",
          ),
        ],
        [
          html.text(
            "Anonymous Reddit clone. Server-rendered with Gleam, Lustre, and HTMX.",
          ),
        ],
      ),
      html.nav(
        [attribute.class("mt-4 flex flex-wrap gap-3 text-xs font-semibold")],
        [
          html.a(
            [
              attribute.href("/r"),
              attribute.class(
                "px-3 py-1 border-2 border-black bg-pulpAmber text-black uppercase tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-yellow-300",
              ),
            ],
            [html.text("Browse subreddits")],
          ),
          html.a(
            [
              attribute.href("/subreddits/new"),
              attribute.class(
                "px-3 py-1 border-2 border-black bg-black text-pulpAmber uppercase tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-zinc-900",
              ),
            ],
            [html.text("Create subreddit")],
          ),
        ],
      ),
      html.div(
        [],
        [
          element.element(
            "button",
            [
              hx.get("/api/hello"),
              hx.target(hx.Selector("#main")),
              hx.swap(hx.InnerHTML),
              attribute.class(
                "mt-4 px-4 py-2 border-2 border-black bg-red-700 text-amber-50 font-semibold uppercase tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-red-800 active:translate-x-[2px] active:translate-y-[2px] active:shadow-none",
              ),
            ],
            [html.text("Load partial via HTMX")],
          ),
        ],
      ),
      html.div(
        [attribute.class("mt-6")],
        [
          html.h2(
            [attribute.class("text-lg font-bold uppercase tracking-[.2em]")],
            [html.text("Subreddits")],
          ),
          html.ul(
            [attribute.class("mt-3 space-y-2")],
            list.map(subreddits, fn(s) {
              html.li(
                [
                  attribute.class(
                    "border-2 border-black bg-amber-100 px-3 py-2 flex items-baseline justify-between",
                  ),
                ],
                [
                  html.a(
                    [
                      attribute.href("/r/" <> s.slug),
                      attribute.class(
                        "font-bold text-pulpRed hover:underline",
                      ),
                    ],
                    [html.text("r/" <> s.slug)],
                  ),
                  html.span(
                    [attribute.class("text-xs uppercase text-zinc-900")],
                    [
                      html.text(
                        s.name <> " · " <> int.to_string(s.views) <> " views",
                      ),
                    ],
                  ),
                ],
              )
            }),
          ),
          html.p(
            [attribute.class("mt-4 text-xs text-zinc-900")],
            [html.text("Create subreddits and posts via XTDB.")],
          ),
        ],
      ),
    ],
  )
}
