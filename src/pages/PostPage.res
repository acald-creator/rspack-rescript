open Emotion.Css
open Emotion.Utils

module PostQuery = %relay(`
  query PostPageQuery($id: ID!) {
    post(id: $id) {
      id
      title
      body
      createdAt
      author {
        name
      }
    }
    posts {
      id
      title
    }
  }
`)

module Typography = Typography.Typography
module Button = Button.Button
module Skeleton = Skeleton.Skeleton
module Prose = Prose.Prose
module ArticleMeta = ArticleMeta.ArticleMeta
module Link = Link.Link

module EntryNav = {
  @react.component
  let make = (~id, ~label, ~title, ~align) => {
    let href = "/posts/" ++ id
    <Link
      href={href}
      variant=#nav
      className={css({
        "display": "flex",
        "flexDirection": "column",
        "gap": "0.35rem",
        "textAlign": align == #"right" ? "right" : "left",
        "minWidth": "0",
        "flex": "1",
      })}>
      <Typography.Overline> {React.string(label)} </Typography.Overline>
      <Typography.Body className={css({"color": Color.textPrimary, "margin": "0"})}>
        {React.string(title)}
      </Typography.Body>
    </Link>
  }
}

module Article = {
  @react.component
  let make = (~id) => {
    let data = PostQuery.use(~variables={id: id})

    switch data.post {
    | None =>
      <div>
        <Typography.Heading level=#h2> {React.string("Entry not found")} </Typography.Heading>
        <Typography.Body className={css({"color": Color.textSecondary})}>
          {React.string("This piece is no longer in the journal.")}
        </Typography.Body>
        <div className={css({"marginTop": "1.5rem"})}>
          <Button variant=#outline onClick={_ => RescriptReactRouter.push("/posts")}>
            {React.string("Back to Posts")}
          </Button>
        </div>
      </div>
    | Some(post) =>
      let index = data.posts->Array.findIndex(entry => entry.id === post.id)
      let newer = index > 0 ? data.posts[index - 1] : None
      let older = index >= 0 ? data.posts[index + 1] : None

      <article>
        <Prose dropCap=true>
          <ArticleMeta author={post.author.name} date={DateFormat.formatLong(post.createdAt)} />
          <Prose.Title> {React.string(post.title)} </Prose.Title>
          {post.body
          ->Excerpt.paragraphs
          ->Array.mapWithIndex((paragraph, index) =>
            <Prose.Paragraph key={Int.toString(index)}> {React.string(paragraph)} </Prose.Paragraph>
          )
          ->React.array}
        </Prose>
        <div
          className={css({
            "display": "flex",
            "justifyContent": "space-between",
            "gap": "2rem",
            "maxWidth": "65ch",
            "marginTop": "3.5rem",
            "paddingTop": "2rem",
            "borderTop": `1px solid ${Color.border}`,
          })}>
          {switch older {
          | Some(entry) => <EntryNav id={entry.id} title={entry.title} label="Older" align=#"left" />
          | None => <span />
          }}
          {switch newer {
          | Some(entry) => <EntryNav id={entry.id} title={entry.title} label="Newer" align=#"right" />
          | None => <span />
          }}
        </div>
        <div className={css({"marginTop": "2rem"})}>
          <Link href="/posts" variant=#subtle> {React.string("All posts")} </Link>
        </div>
      </article>
    }
  }
}

@react.component
let make = (~id) => {
  let containerStyles = css({
    "padding": "4rem 1rem 6rem",
    "maxWidth": "720px",
    "margin": "0 auto",
  })

  <div className={containerStyles}>
    <RescriptReactErrorBoundary
      fallback={_ =>
        <Typography.Body className={css({"color": Color.textSecondary})}>
          {React.string("Unable to load this entry.")}
        </Typography.Body>}>
      <React.Suspense
        fallback={<div className={css({"display": "flex", "flexDirection": "column", "gap": "1rem"})}>
          <Skeleton variant=#title />
          <Skeleton.Stack count=5 />
        </div>}>
        <Article id />
      </React.Suspense>
    </RescriptReactErrorBoundary>
  </div>
}
