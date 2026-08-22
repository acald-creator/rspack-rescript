open Emotion.Css
open Emotion.Utils

module Skeleton = Skeleton.Skeleton
module PostTeaser = PostTeaser.PostTeaser
module Typography = Typography.Typography

module PostsQuery = %relay(`
  query PostsPageQuery {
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

module PostsList = {
  @react.component
  let make = () => {
    let data = PostsQuery.use(~variables=())

    <div>
      {data.posts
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
    </div>
  }
}

module ServerUnavailable = {
  @react.component
  let make = () => {
    let containerStyles = css({
      "borderTop": `2px solid ${Color.primary}`,
      "padding": "2rem 0",
    })

    <div className={containerStyles}>
      <Typography.Heading level=#h3>
        {React.string("GraphQL Server Not Running")}
      </Typography.Heading>
      <Typography.Body className={css({"color": Color.textSecondary})}>
        {React.string("Start the mock server to see posts:")}
      </Typography.Body>
      <code
        className={css({
          "display": "block",
          "padding": "0.75rem 1rem",
          "marginTop": "0.75rem",
          "backgroundColor": Color.bgElevated,
          "fontSize": "0.875rem",
          "color": Color.primary,
        })}>
        {React.string("bun run dev:server")}
      </code>
    </div>
  }
}

@react.component
let make = () => {
  let auth = AuthContext.useAuth()
  let writePath = switch auth.state {
  | AuthContext.LoggedIn(_) => "/journal"
  | AuthContext.LoggedOut => "/login"
  }
  let writeLabel = switch auth.state {
  | AuthContext.LoggedIn(_) => "Write in the journal"
  | AuthContext.LoggedOut => "Sign in to write"
  }

  let containerStyles = css({
    "padding": "4rem 1rem",
    "maxWidth": "680px",
    "margin": "0 auto",
  })

  <div className={containerStyles}>
    <div
      className={css({
        "display": "flex",
        "justifyContent": "space-between",
        "alignItems": "flex-end",
        "gap": "1rem",
        "marginBottom": "2rem",
      })}>
      <div>
        <Typography.Overline> {React.string("Index")} </Typography.Overline>
        <Typography.Heading level=#h1 size=#"3xl" className={css({"marginTop": "0.5rem"})}>
          {React.string("All writing")}
        </Typography.Heading>
      </div>
      <a
        href={writePath}
        onClick={evt => {
          evt->ReactEvent.Mouse.preventDefault
          RescriptReactRouter.push(writePath)
        }}
        className={css({
          "color": Color.primary,
          "fontSize": "0.75rem",
          "letterSpacing": "0.08em",
          "textTransform": "uppercase",
          "textDecoration": "none",
          "fontWeight": "600",
          "whiteSpace": "nowrap",
        })}>
        {React.string(writeLabel)}
      </a>
    </div>
    <RescriptReactErrorBoundary fallback={_ => <ServerUnavailable />}>
      <React.Suspense
        fallback={<div className={css({"display": "flex", "flexDirection": "column", "gap": "2rem"})}>
          <Skeleton variant=#title width="40%" />
          <Skeleton.Stack count=3 />
          <Skeleton variant=#title width="55%" />
          <Skeleton.Stack count=2 />
        </div>}>
        <PostsList />
      </React.Suspense>
    </RescriptReactErrorBoundary>
  </div>
}
