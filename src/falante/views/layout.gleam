//// Layout view: full HTML document with HTMX script and main content area.
import lustre/attribute
import lustre/element
import lustre/element/html

const tailwind_cdn_url: String = "https://cdn.tailwindcss.com"
const htmx_script_url: String = "https://unpkg.com/htmx.org@1.9.10"

/// Wraps main content in a full document with doctype, head (HTMX script), and body.
pub fn layout(main_content: element.Element(Nil)) -> element.Element(Nil) {
  html.html([], [
    html.head([], [
      html.meta([attribute.attribute("charset", "utf-8")]),
      html.meta([
        attribute.attribute("name", "viewport"),
        attribute.attribute("content", "width=device-width, initial-scale=1"),
      ]),
      html.title([], "Falante"),
      html.script([attribute.src(tailwind_cdn_url)], ""),
      html.script(
        [],
        "tailwind.config = { theme: { extend: { colors: { pulpRed: '#8b0000', pulpAmber: '#ffdf7e', nightInk: '#05020a' } } } }",
      ),
      html.script([attribute.src(htmx_script_url)], ""),
    ]),
    html.body(
      [
        attribute.class("bg-nightInk text-zinc-100 min-h-screen"),
      ],
      [
        html.header(
          [
            attribute.class(
              "border-b-4 border-black bg-pulpAmber text-black",
            ),
          ],
          [
            html.nav(
              [
                attribute.class(
                  "max-w-4xl mx-auto flex gap-6 px-6 py-3 uppercase text-xs tracking-[.25em] font-semibold",
                ),
              ],
              [
                html.a(
                  [attribute.href("/"), attribute.class("hover:underline")],
                  [html.text("Home")],
                ),
                html.a(
                  [attribute.href("/r"), attribute.class("hover:underline")],
                  [html.text("Subreddits")],
                ),
                html.a(
                  [
                    attribute.href("/subreddits/new"),
                    attribute.class("hover:underline"),
                  ],
                  [html.text("New subreddit")],
                ),
              ],
            ),
          ],
        ),
        html.main(
          [
            attribute.id("main"),
            attribute.class(
              "max-w-4xl mx-auto mt-6 mb-10 px-6 py-6 bg-pulpAmber text-black border-4 border-black shadow-[8px_8px_0_0_rgba(0,0,0,1)]",
            ),
          ],
          [main_content],
        ),
      ],
    ),
  ])
}
