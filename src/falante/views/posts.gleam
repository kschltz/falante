//// Posts index and creation form views for a subreddit.
import falante/domain
import gleam/list
import hx
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn index(
  subreddit: domain.Subreddit,
  posts: List(domain.Post),
) -> element.Element(Nil) {
  html.div(
    [attribute.class("space-y-4")],
    [
      html.div(
        [
          attribute.class(
            "border-2 border-black bg-amber-100 px-3 py-3 space-y-1",
          ),
        ],
        [
          html.h1(
            [attribute.class("text-2xl font-black tracking-tight text-pulpRed")],
            [html.text("r/" <> subreddit.slug)],
          ),
          html.p(
            [attribute.class("text-sm text-zinc-800")],
            [html.text(subreddit.description)],
          ),
        ],
      ),
      html.p(
        [],
        [
          html.a(
            [
              attribute.href("/r/" <> subreddit.slug <> "/new"),
              attribute.class(
                "inline-block px-3 py-1 border-2 border-black bg-black text-pulpAmber uppercase text-xs tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-zinc-900",
              ),
            ],
            [html.text("Create post")],
          ),
        ],
      ),
      html.ul(
        [attribute.class("mt-3 space-y-2")],
        list.map(posts, fn(p) {
          html.li(
            [
              attribute.class(
                "border-2 border-black bg-amber-50 px-3 py-2",
              ),
            ],
            [
              html.a(
                [
                  attribute.href("/r/" <> subreddit.slug <> "/" <> p.id),
                  attribute.class(
                    "font-semibold text-black hover:underline",
                  ),
                ],
                [html.text(p.title)],
              ),
            ],
          )
        }),
      ),
    ],
  )
}

pub fn new_form(subreddit: domain.Subreddit) -> element.Element(Nil) {
  html.div(
    [attribute.class("space-y-4")],
    [
      html.h1(
        [attribute.class("text-3xl font-black tracking-tight text-pulpRed")],
        [html.text("Create post in r/" <> subreddit.slug)],
      ),
      html.form(
        [
          attribute.attribute("method", "post"),
          attribute.attribute("action", "/r/" <> subreddit.slug <> "/posts"),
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
                [html.text("Title")],
              ),
              html.input([
                attribute.type_("text"),
                attribute.name("title"),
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
                [html.text("Body")],
              ),
              html.textarea(
                [
                  attribute.name("body"),
                  attribute.attribute("rows", "5"),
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
              hx.post("/r/" <> subreddit.slug <> "/posts"),
              hx.target(hx.Selector("#main")),
              hx.swap(hx.OuterHTML),
              attribute.class(
                "px-4 py-2 border-2 border-black bg-black text-pulpAmber font-semibold uppercase tracking-[.2em] shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-zinc-900 active:translate-x-[2px] active:translate-y-[2px] active:shadow-none",
              ),
            ],
            [html.text("Create post")],
          ),
        ],
      ),
    ],
  )
}

