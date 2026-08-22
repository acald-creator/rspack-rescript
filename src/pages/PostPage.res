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

module Link = {
  @react.component
  let make = (~id, ~label, ~title, ~align) => {
    let href = "/posts/" ++ id
    <a
      href={href}
      onClick={evt => {
        evt->ReactEvent.Mouse.preventDefault
        RescriptReactRouter.push(href)
      }}
      className={css({
        "display": "flex",
        "flexDirection": "column",
        "gap": "0.35rem",
        "textDecoration": "none",
        "textAlign": align == #"right" ? "right" : "left",
        "minWidth": "0",
        "flex": "1",
      })}>
      <Typography.Overline> {React.string(label)} </Typography.Overline>
      <Typography.Body className={css({"color": Color.textPrimary, "margin": "0"})}>
        {React.string(title)}
      </Typography.Body>
    </a>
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
      let articleStyles = css({
        "maxWidth": "65ch",
      })
      let metaStyles = css({
        "display": "flex",
        "gap": "0.75rem",
        "alignItems": "center",
        "marginBottom": "1.5rem",
        "paddingBottom": "1.5rem",
        "borderBottom": `1px solid ${Color.border}`,
      })
      let bodyStyles = css({
        "fontFamily": Theme.Theme.Typography.fontFamily["serif"],
        "fontSize": "1.2rem",
        "lineHeight": "1.8",
        "color": Color.textPrimary,
        "margin": "0 0 1.5em",
      })

      <article className={articleStyles}>
        <div className={metaStyles}>
          <Typography.Overline> {React.string(post.author.name)} </Typography.Overline>
          <span className={css({"color": Color.textSecondary})}> {React.string("·")} </span>
          <Typography.Overline> {React.string(DateFormat.formatLong(post.createdAt))} </Typography.Overline>
        </div>
        <Typography.Display size=#"3xl" className={css({"marginBottom": "2rem"})}>
          {React.string(post.title)}
        </Typography.Display>
        {post.body
        ->Excerpt.paragraphs
        ->Array.mapWithIndex((paragraph, index) =>
          <p key={Int.toString(index)} className={bodyStyles}> {React.string(paragraph)} </p>
        )
        ->React.array}
        <div
          className={css({
            "display": "flex",
            "justifyContent": "space-between",
            "gap": "2rem",
            "marginTop": "3.5rem",
            "paddingTop": "2rem",
            "borderTop": `1px solid ${Color.border}`,
          })}>
          {switch older {
          | Some(entry) => <Link id={entry.id} title={entry.title} label="Older" align=#"left" />
          | None => <span />
          }}
          {switch newer {
          | Some(entry) => <Link id={entry.id} title={entry.title} label="Newer" align=#"right" />
          | None => <span />
          }}
        </div>
        <div className={css({"marginTop": "2rem"})}>
          <Button variant=#ghost onClick={_ => RescriptReactRouter.push("/posts")}>
            {React.string("All posts")}
          </Button>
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
