//// Subreddits index and creation form views.
import falante/domain
import gleam/int
import gleam/list
import hx
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn index(subreddits: List(domain.Subreddit)) -> element.Element(Nil) {
  html.div(
    [attribute.class("space-y-4")],
    [
      html.h1(
        [attribute.class("text-3xl font-black tracking-tight text-pulpRed")],
        [html.text("Subreddits")],
      ),
      html.p(
        [],
        [
          html.a(
            [
              attribute.href("/subreddits/new"),
              attribute.class(
                "inline-block px-3 py-1 border-2 border-black bg-black text-pulpAmber uppercase text-xs tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-zinc-900",
              ),
            ],
            [html.text("Create a subreddit")],
          ),
        ],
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
                  attribute.class("font-bold text-pulpRed hover:underline"),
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
    ],
  )
}

pub fn new_form() -> element.Element(Nil) {
  html.div(
    [attribute.class("space-y-4")],
    [
      html.h1(
        [attribute.class("text-3xl font-black tracking-tight text-pulpRed")],
        [html.text("Create subreddit")],
      ),
      html.form(
        [
          attribute.attribute("method", "post"),
          attribute.attribute("action", "/subreddits"),
          attribute.class("space-y-4"),
        ],
        [
          html.div(
            [],
            [
              html.label(
                [
                  attribute.class(
                    "block text-xs font-semibold tracking-[.2em] mb-1 text-zinc-800 uppercase",
                  ),
                ],
                [html.text("Name")],
              ),
              html.input([
                attribute.type_("text"),
                attribute.name("name"),
                attribute.attribute("required", "required"),
                attribute.class(
                  "w-full border-2 border-black bg-pulpAmber px-2 py-1 focus:outline-none focus:bg-amber-100",
                ),
              ]),
            ],
          ),
          html.div(
            [],
            [
              html.label(
                [
                  attribute.class(
                    "block text-xs font-semibold tracking-[.2em] mb-1 text-zinc-800 uppercase",
                  ),
                ],
                [html.text("Slug (e.g. gleam)")],
              ),
              html.input([
                attribute.type_("text"),
                attribute.name("slug"),
                attribute.attribute("required", "required"),
                attribute.class(
                  "w-full border-2 border-black bg-pulpAmber px-2 py-1 focus:outline-none focus:bg-amber-100",
                ),
              ]),
            ],
          ),
          html.div(
            [],
            [
              html.label(
                [
                  attribute.class(
                    "block text-xs font-semibold tracking-[.2em] mb-1 text-zinc-800 uppercase",
                  ),
                ],
                [html.text("Description")],
              ),
              html.textarea(
                [
                  attribute.name("description"),
                  attribute.attribute("rows", "3"),
                  attribute.class(
                    "w-full border-2 border-black bg-pulpAmber px-2 py-2 focus:outline-none focus:bg-amber-100",
                  ),
                ],
                "",
              ),
            ],
          ),
          html.button(
            [
              attribute.type_("submit"),
              // Progressive enhancement: submit via HTMX if available.
              hx.post("/subreddits"),
              hx.target(hx.Selector("#main")),
              hx.swap(hx.OuterHTML),
              attribute.class(
                "px-4 py-2 border-2 border-black bg-black text-pulpAmber font-semibold uppercase tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-zinc-900 active:translate-x-[2px] active:translate-y-[2px] active:shadow-none",
              ),
            ],
            [html.text("Create subreddit")],
          ),
        ],
      ),
    ],
  )
}

