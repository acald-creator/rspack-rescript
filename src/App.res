open Emotion.Css

Emotion.Css.injectGlobal(`
#root {
  width: 100%;
  min-height: 100vh;
}
`)

module AppShell = {
  @react.component
  let make = () => {
    let url = RescriptReactRouter.useUrl()
    let isJournal = switch url.path {
    | list{"journal", ..._} => true
    | _ => false
    }

    <div className={css({"display": "flex", "flexDirection": "column", "minHeight": "100vh"})}>
      <NavBar.NavBar />
      <main className={css({"flex": "1", "display": "flex", "flexDirection": "column"})}>
        <Router />
      </main>
      {isJournal
        ? React.null
        : <footer
            className={css({
              "padding": "2rem 1rem",
              "textAlign": "center",
              "maxWidth": "680px",
              "margin": "0 auto",
              "width": "100%",
              "borderTop": `1px solid ${Theme.Theme.Colors.border["default"]}`,
            })}>
            <div
              className={css({
                "display": "flex",
                "flexWrap": "wrap",
                "justifyContent": "center",
                "gap": "1.25rem",
                "marginBottom": "0.75rem",
              })}>
              {["/about", "/posts", "/components"]
              ->Array.map(path => {
                let label = switch path {
                | "/about" => "About"
                | "/posts" => "Posts"
                | _ => "Components"
                }
                <a
                  key={path}
                  href={path}
                  className={css({"color": Theme.Theme.Colors.text["secondary"]})}
                  onClick={evt => {
                    evt->ReactEvent.Mouse.preventDefault
                    RescriptReactRouter.push(path)
                  }}>
                  {React.string(label)}
                </a>
              })
              ->React.array}
            </div>
            <Typography.Typography.Caption>
              {React.string("The Journal")}
            </Typography.Typography.Caption>
          </footer>}
    </div>
  }
}

module App = {
  @react.component
  let make = () => {
    <AuthContext.Provider>
      <RescriptRelayReact.Context.Provider environment={RelayEnv.environment}>
        <AppShell />
      </RescriptRelayReact.Context.Provider>
    </AuthContext.Provider>
  }
}
