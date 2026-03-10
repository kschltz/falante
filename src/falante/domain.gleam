//// Domain types for Falante. All use _id for XTDB primary key convention.
import gleam/option

pub type Subreddit {
  Subreddit(
    id: String,
    name: String,
    slug: String,
    description: String,
    created_at: String,
    views: Int,
  )
}

pub type Session {
  Session(
    id: String,
    alias: String,
    created_at: String,
  )
}

pub type Post {
  Post(
    id: String,
    subreddit_id: String,
    author_session_id: String,
    title: String,
    body: String,
    created_at: String,
    score: Int,
  )
}

pub type Comment {
  Comment(
    id: String,
    post_id: String,
    parent_id: option.Option(String),
    author_session_id: String,
    body: String,
    created_at: String,
    score: Int,
  )
}

pub type VoteDirection {
  Up
  Down
}
