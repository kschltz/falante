//// Single post view with comments and voting controls.
import falante/domain
import gleam/list
import lustre/attribute
import lustre/element
import lustre/element/html

pub fn show(
  subreddit: domain.Subreddit,
  post: domain.Post,
  comments: List(domain.Comment),
) -> element.Element(Nil) {
  html.div(
    [attribute.class("space-y-4")],
    [
      html.p(
        [],
        [
          html.a(
            [
              attribute.href("/r/" <> subreddit.slug),
              attribute.class(
                "text-xs uppercase tracking-[.2em] underline decoration-2",
              ),
            ],
            [html.text("← Back")],
          ),
        ],
      ),
      html.h1(
        [attribute.class("text-3xl font-black tracking-tight text-pulpRed")],
        [html.text(post.title)],
      ),
      html.p(
        [attribute.class("text-sm leading-snug text-zinc-900")],
        [html.text(post.body)],
      ),
      html.h2(
        [attribute.class("mt-4 text-lg font-bold uppercase tracking-[.2em]")],
        [html.text("Comments")],
      ),
      comment_list(comments),
      comment_form(subreddit, post),
    ],
  )
}

pub fn comment_list(comments: List(domain.Comment)) -> element.Element(Nil) {
  html.ul(
    [attribute.class("mt-3 space-y-3")],
    list.map(comments, fn(c) {
      html.li(
        [
          attribute.class(
            "flex items-start gap-2",
          ),
        ],
        [
          html.div(
            [
              attribute.class(
                "relative max-w-md md:max-w-lg break-words",
              ),
            ],
            [
              html.div(
                [
                  attribute.class(
                    "inline-block border-2 border-black bg-pulpAmber px-3 py-2",
                  ),
                ],
                [
                  html.p(
                    [
                      attribute.class(
                        "text-sm text-zinc-900 break-all whitespace-normal",
                      ),
                    ],
                    [html.text(c.body)],
                  ),
                ],
              ),
              html.span(
                [
                  attribute.class(
                    "absolute -left-1 top-3 w-3 h-3 bg-pulpAmber border-l-2 border-b-2 border-black rotate-45",
                  ),
                ],
                [],
              ),
            ],
          ),
        ],
      )
    }),
  )
}

pub fn comment_form(
  subreddit: domain.Subreddit,
  post: domain.Post,
) -> element.Element(Nil) {
  html.form(
    [
      attribute.attribute("method", "post"),
      attribute.attribute(
        "action",
        "/r/" <> subreddit.slug <> "/" <> post.id <> "/comments",
      ),
      attribute.class("mt-4 space-y-2"),
    ],
    [
      html.textarea([
        attribute.name("body"),
        attribute.attribute("rows", "3"),
        attribute.attribute("maxlength", "254"),
        attribute.class(
          "w-full border-2 border-black bg-pulpAmber px-2 py-2 focus:outline-none focus:bg-amber-100",
        ),
      ], ""),
      html.button(
        [
          attribute.type_("submit"),
          attribute.class(
            "px-4 py-2 border-2 border-black bg-black text-pulpAmber font-semibold uppercase tracking-[.2em] text-xs shadow-[4px_4px_0_0_rgba(0,0,0,1)] hover:bg-zinc-900 active:translate-x-[2px] active:translate-y-[2px] active:shadow-none",
          ),
        ],
        [html.text("Add comment")],
      ),
    ],
  )
}

