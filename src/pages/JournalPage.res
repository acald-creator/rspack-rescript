open Emotion.Css
open Emotion.Utils

module PostsQuery = %relay(`
  query JournalPageQuery {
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

module CreatePostMutation = %relay(`
  mutation JournalPageCreatePostMutation($title: String!, $body: String!) {
    createPost(title: $title, body: $body) {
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

module UpdatePostMutation = %relay(`
  mutation JournalPageUpdatePostMutation($id: ID!, $title: String!, $body: String!) {
    updatePost(id: $id, title: $title, body: $body) {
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
module Alert = Alert.Alert
module Skeleton = Skeleton.Skeleton
module Input = Input.Input
module Textarea = Textarea.Textarea
module FormField = FormField.FormField
module ArticleMeta = ArticleMeta.ArticleMeta
module IconButton = IconButton.IconButton
module Chip = Chip.Chip

module Desk = {

type selection =
  | NewEntry
  | Existing(string)

type notice =
  | Quiet
  | Saved
  | EmptyFields
  | SaveFailed

let inputValue: ReactEvent.Form.t => string = %raw(`function(evt) { return evt.target.value }`)

let prependCreatedPost = (store, _response) => {
  switch store->RescriptRelay.RecordSourceSelectorProxy.getRootField(~fieldName="createPost") {
  | None => ()
  | Some(created) => {
      let root = store->RescriptRelay.RecordSourceSelectorProxy.getRoot
      let existing =
        root
        ->RescriptRelay.RecordProxy.getLinkedRecords(~name="posts")
        ->Option.getOr([])
      let _ = root->RescriptRelay.RecordProxy.setLinkedRecords(
        ~records=Array.concat([Some(created)], existing),
        ~name="posts",
      )
    }
  }
}

@react.component
let make = () => {
  let url = RescriptReactRouter.useUrl()
  let data = PostsQuery.use(~variables=())
  let (createPost, isCreating) = CreatePostMutation.use()
  let (updatePost, isUpdating) = UpdatePostMutation.use()

  let selection = switch url.path {
  | list{"journal", "new"} => NewEntry
  | list{"journal", id} => Existing(id)
  | _ =>
    switch data.posts[0] {
    | Some(post) => Existing(post.id)
    | None => NewEntry
    }
  }

  let selectedPost = switch selection {
  | NewEntry => None
  | Existing(id) => data.posts->Array.find(post => post.id === id)
  }

  let (title, setTitle) = React.useState(() => "")
  let (body, setBody) = React.useState(() => "")
  let (notice, setNotice) = React.useState(() => Quiet)

  let selectionKey = switch selection {
  | NewEntry => "new"
  | Existing(id) => id
  }

  React.useEffect1(() => {
    switch (selection, selectedPost) {
    | (NewEntry, _) => {
        setTitle(_ => "")
        setBody(_ => "")
        setNotice(_ => Quiet)
      }
    | (Existing(_), Some(post)) => {
        setTitle(_ => post.title)
        setBody(_ => post.body)
        setNotice(_ => Quiet)
      }
    | (Existing(_), None) => ()
    }
    None
  }, [selectionKey])

  let saving = isCreating || isUpdating

  let handleSave = _evt => {
    let nextTitle = title->String.trim
    let nextBody = body->String.trim
    if nextTitle === "" || nextBody === "" {
      setNotice(_ => EmptyFields)
    } else {
      switch selection {
      | NewEntry =>
        createPost(
          ~variables={title: nextTitle, body: nextBody},
          ~updater=prependCreatedPost,
          ~onCompleted=(response, _errors) => {
            setNotice(_ => Saved)
            RescriptReactRouter.push("/journal/" ++ response.createPost.id)
          },
          ~onError=_ => setNotice(_ => SaveFailed),
        )->ignore
      | Existing(id) =>
        updatePost(
          ~variables={id, title: nextTitle, body: nextBody},
          ~onCompleted=(_response, _errors) => setNotice(_ => Saved),
          ~onError=_ => setNotice(_ => SaveFailed),
        )->ignore
      }
    }
  }

  let shellStyles = css({
    "display": "grid",
    "gridTemplateColumns": "minmax(240px, 22rem) 1fr",
    "minHeight": "calc(100vh - 6.75rem)",
    "borderTop": `1px solid ${Color.border}`,
    "@media (max-width: 800px)": {
      "gridTemplateColumns": "1fr",
      "minHeight": "auto",
    },
  })

  let listStyles = css({
    "borderRight": `1px solid ${Color.border}`,
    "backgroundColor": Color.bgPrimary,
    "display": "flex",
    "flexDirection": "column",
    "minHeight": "0",
  })

  let listHeaderStyles = css({
    "padding": "1.5rem 1.5rem 1rem",
    "display": "flex",
    "justifyContent": "space-between",
    "alignItems": "flex-end",
    "gap": "1rem",
    "borderBottom": `1px solid ${Color.border}`,
  })

  let cardStyles = (~active) =>
    css({
      "display": "block",
      "padding": "1.25rem 1.5rem",
      "borderBottom": `1px solid ${Color.border}`,
      "textDecoration": "none",
      "color": "inherit",
      "cursor": "pointer",
      "backgroundColor": active ? Color.bgSecondary : "transparent",
      "borderLeft": active ? `4px solid ${Color.primary}` : "4px solid transparent",
      ":hover": {
        "backgroundColor": Color.bgSecondary,
      },
    })

  let paneStyles = css({
    "position": "relative",
    "backgroundColor": Color.bgSecondary,
    "display": "flex",
    "flexDirection": "column",
    "minHeight": "0",
  })

  let editorWrapStyles = css({
    "flex": "1",
    "overflowY": "auto",
    "padding": "3rem max(1.5rem, 8vw) 8rem",
  })

  let editorStyles = css({
    "maxWidth": "65ch",
    "margin": "0 auto",
    "width": "100%",
  })

  let titleInputStyles = css({
    "fontFamily": Theme.Theme.Typography.fontFamily["serif"],
    "fontSize": "clamp(2rem, 4vw, 3rem)",
    "fontWeight": "400",
    "lineHeight": "1.15",
    "letterSpacing": "-0.02em",
    "marginBottom": "1.5rem",
  })

  let toolbarStyles = css({
    "position": "absolute",
    "bottom": "1.5rem",
    "left": "0",
    "right": "0",
    "display": "flex",
    "justifyContent": "center",
    "pointerEvents": "none",
  })

  let toolbarInnerStyles = css({
    "pointerEvents": "auto",
    "display": "flex",
    "alignItems": "center",
    "gap": "0.75rem",
    "padding": "0.5rem 0.75rem",
    "borderRadius": Border.getRadius("full"),
    "border": `1px solid ${Color.border}`,
    "backgroundColor": Color.bgPrimary,
  })

  let entryCount = Int.toString(Array.length(data.posts))

  <div className={shellStyles}>
    <section className={listStyles}>
      <div className={listHeaderStyles}>
        <div>
          <Typography.Heading level=#h2 size=#lg> {React.string("Journal")} </Typography.Heading>
          <Typography.Caption>
            {React.string(entryCount ++ (data.posts->Array.length === 1 ? " entry" : " entries"))}
          </Typography.Caption>
        </div>
        <IconButton
          label="New entry"
          variant=#ghost
          size=#sm
          onClick={_ => RescriptReactRouter.push("/journal/new")}>
          {React.string("＋")}
        </IconButton>
      </div>
      <div className={css({"overflowY": "auto", "flex": "1"})}>
        <a
          href="/journal/new"
          className={cardStyles(~active=selection == NewEntry)}
          onClick={evt => {
            evt->ReactEvent.Mouse.preventDefault
            RescriptReactRouter.push("/journal/new")
          }}>
          <Typography.Overline> {React.string("Draft")} </Typography.Overline>
          <Typography.Heading level=#h3 size=#lg className={css({"marginTop": "0.35rem"})}>
            {React.string("New entry")}
          </Typography.Heading>
          <Typography.Body className={css({"color": Color.textSecondary, "margin": "0.35rem 0 0"})}>
            {React.string("Start a blank page in the desk.")}
          </Typography.Body>
        </a>
        {data.posts
        ->Array.map(post => {
          let active = switch selection {
          | Existing(id) => id === post.id
          | NewEntry => false
          }
          <a
            key={post.id}
            href={"/journal/" ++ post.id}
            className={cardStyles(~active)}
            onClick={evt => {
              evt->ReactEvent.Mouse.preventDefault
              RescriptReactRouter.push("/journal/" ++ post.id)
            }}>
            <Typography.Overline> {React.string(DateFormat.formatShort(post.createdAt))} </Typography.Overline>
            <Typography.Heading level=#h3 size=#lg className={css({"marginTop": "0.35rem"})}>
              {React.string(post.title)}
            </Typography.Heading>
            <Typography.Body className={css({"color": Color.textSecondary, "margin": "0.35rem 0 0"})}>
              {React.string(Excerpt.fromBody(post.body))}
            </Typography.Body>
          </a>
        })
        ->React.array}
      </div>
    </section>
    <section className={paneStyles}>
      <div className={editorWrapStyles}>
        <div className={editorStyles}>
          {switch (selection, selectedPost) {
          | (Existing(_), None) =>
            <Typography.Body className={css({"color": Color.textSecondary})}>
              {React.string("That entry is not in this desk.")}
            </Typography.Body>
          | _ =>
            <>
              <ArticleMeta
                date={switch selectedPost {
                | Some(post) => DateFormat.formatLong(post.createdAt)
                | None => "Unpublished draft"
                }}
              />
              <Chip className={css({"marginBottom": "1.25rem"})}>
                {React.string(selection == NewEntry ? "#draft" : "#desk")}
              </Chip>
              <FormField label="Title" htmlFor="entry-title" hideLabel=true>
                <Input
                  id="entry-title"
                  variant=#editorial
                  className={titleInputStyles}
                  placeholder="Title"
                  ariaLabel="Entry title"
                  value={title}
                  onChange={evt => {
                    let value = inputValue(evt)
                    setTitle(_ => value)
                  }}
                />
              </FormField>
              <FormField label="Entry" htmlFor="entry-body" hideLabel=true>
                <Textarea
                  id="entry-body"
                  variant=#editorial
                  placeholder="Write the entry…"
                  ariaLabel="Entry body"
                  value={body}
                  rows=16
                  onChange={evt => {
                    let value = inputValue(evt)
                    setBody(_ => value)
                  }}
                />
              </FormField>
            </>
          }}
        </div>
      </div>
      {switch notice {
      | Quiet => React.null
      | Saved =>
        <div className={css({"padding": "0 1.5rem 5.5rem"})}>
          <Alert variant=#success> {React.string("Saved.")} </Alert>
        </div>
      | EmptyFields =>
        <div className={css({"padding": "0 1.5rem 5.5rem"})}>
          <Alert variant=#warning>
            {React.string("Title and entry both need a little ink.")}
          </Alert>
        </div>
      | SaveFailed =>
        <div className={css({"padding": "0 1.5rem 5.5rem"})}>
          <Alert variant=#error> {React.string("Could not save this entry.")} </Alert>
        </div>
      }}
      <div className={toolbarStyles}>
        <div className={toolbarInnerStyles}>
          <IconButton
            label="View posts"
            variant=#ghost
            onClick={_ => RescriptReactRouter.push("/posts")}>
            {React.string("☰")}
          </IconButton>
          <Button size=#sm variant=#primary disabled=saving onClick={handleSave}>
            {React.string(saving ? "Saving…" : "Save")}
          </Button>
        </div>
      </div>
    </section>
  </div>
}
}

@react.component
let make = () => {
  <RescriptReactErrorBoundary
    fallback={_ =>
      <div className={css({"padding": "4rem 1.5rem"})}>
        <Typography.Body className={css({"color": Color.textSecondary})}>
          {React.string("The journal desk could not load.")}
        </Typography.Body>
      </div>}>
    <React.Suspense
      fallback={<div className={css({"padding": "4rem 1.5rem", "maxWidth": "40rem"})}>
        <Skeleton variant=#title />
        <Skeleton.Stack count=4 className={css({"marginTop": "1.25rem"})} />
      </div>}>
      <Desk />
    </React.Suspense>
  </RescriptReactErrorBoundary>
}
