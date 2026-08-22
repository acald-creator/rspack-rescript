open Emotion.Css
open Emotion.Utils

module PostsQuery = %relay(`
  query HomePageQuery {
    posts {
      id
      title
      body
      createdAt
      author {
        name
      }
    }
  }
`)

module Typography = Typography.Typography
module Button = Button.Button
module Skeleton = Skeleton.Skeleton
module PostTeaser = PostTeaser.PostTeaser

module Latest = {
  @react.component
  let make = () => {
    let data = PostsQuery.use(~variables=())
    let auth = AuthContext.useAuth()

    let rest = data.posts->Array.slice(~start=1)
    let writePath = switch auth.state {
    | AuthContext.LoggedIn(_) => "/journal"
    | AuthContext.LoggedOut => "/login"
    }
    let writeLabel = switch auth.state {
    | AuthContext.LoggedIn(_) => "Write in the journal"
    | AuthContext.LoggedOut => "Sign in to write"
    }

    <div>
      {switch data.posts[0] {
      | None =>
        <Typography.Body className={css({"color": Color.textSecondary})}>
          {React.string("No entries yet. The desk is empty.")}
        </Typography.Body>
      | Some(featured) =>
        <PostTeaser
          id={featured.id}
          title={featured.title}
          body={featured.body}
          authorName={featured.author.name}
          createdAt={featured.createdAt}
          size=#featured
        />
      }}
      {rest->Array.length > 0
        ? <Typography.Overline className={css({"marginBottom": "1.5rem", "display": "block"})}>
            {React.string("Recent writing")}
          </Typography.Overline>
        : React.null}
      {rest
      ->Array.map(post => {
        <PostTeaser
          key={post.id}
          id={post.id}
          title={post.title}
          body={post.body}
          authorName={post.author.name}
          createdAt={post.createdAt}
        />
      })
      ->React.array}
      <div
        className={css({
          "display": "flex",
          "flexWrap": "wrap",
          "gap": "0.75rem",
          "marginTop": "0.5rem",
        })}>
        <Button variant=#outline onClick={_ => RescriptReactRouter.push("/posts")}>
          {React.string("All posts")}
        </Button>
        <Button variant=#ghost onClick={_ => RescriptReactRouter.push(writePath)}>
          {React.string(writeLabel)}
        </Button>
      </div>
    </div>
  }
}

@react.component
let make = () => {
  let containerStyles = css({
    "padding": "4rem 1rem 5rem",
    "maxWidth": "680px",
    "margin": "0 auto",
  })

  <div className={containerStyles}>
    <Typography.Overline> {React.string("The Journal")} </Typography.Overline>
    <Typography.Display size=#"4xl" className={css({"marginTop": "1rem"})}>
      {React.string("Notes in the open. Writing at the desk.")}
    </Typography.Display>
    <Typography.Body
      className={css({
        "color": Color.textSecondary,
        "fontStyle": "italic",
        "margin": "1.5rem 0 3rem",
      })}>
      {React.string("Read the catalog without signing in. Open a full entry. Sit down to write when you have something to keep.")}
    </Typography.Body>
    <RescriptReactErrorBoundary
      fallback={_ =>
        <Typography.Body className={css({"color": Color.textSecondary})}>
          {React.string("The catalog could not load.")}
        </Typography.Body>}>
      <React.Suspense
        fallback={<div
          className={css({"display": "flex", "flexDirection": "column", "gap": "1.5rem"})}>
          <Skeleton variant=#title />
          <Skeleton.Stack count=3 />
        </div>}>
        <Latest />
      </React.Suspense>
    </RescriptReactErrorBoundary>
  </div>
}
