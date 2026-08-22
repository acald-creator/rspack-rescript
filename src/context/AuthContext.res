type user = OAuthPkce.userInfo

type authState =
  | LoggedOut
  | LoggedIn(user)

type authActions = {
  state: authState,
  login: unit => promise<unit>,
  logout: unit => unit,
  handleCallback: string => promise<unit>,
}

let context = React.createContext({
  state: LoggedOut,
  login: async () => (),
  logout: () => (),
  handleCallback: async (_) => (),
})

module ContextProvider = {
  let make = React.Context.provider(context)
}

let setWindowLocation: string => unit = %raw(`function(url) { window.location.href = url }`)

type callbackParams = {code: Nullable.t<string>, state: Nullable.t<string>}

let parseCallbackParams: string => callbackParams = %raw(`
  function(search) {
    var url = new URL("http://localhost" + search);
    return { code: url.searchParams.get("code"), state: url.searchParams.get("state") };
  }
`)

let getStoredState: unit => Nullable.t<string> = %raw(`
  function() { return sessionStorage.getItem("pkce_state"); }
`)

module Provider = {
  @react.component
  let make = (~children) => {
    let (state, setState) = React.useState(() => LoggedOut)

    let login = async () => {
      let url = await OAuthPkce.startAuth(DemoApi.oauthConfig())
      setWindowLocation(url)
    }

    let logout = () => {
      setState(_ => LoggedOut)
      RescriptReactRouter.push("/login")
    }

    let handleCallback = async (search: string) => {
      let params = parseCallbackParams(search)
      let code = params.code->Nullable.toOption
      let returnedState = params.state->Nullable.toOption
      let storedState = getStoredState()->Nullable.toOption

      switch (code, returnedState, storedState) {
      | (Some(c), Some(rs), Some(ss)) if rs === ss => {
          let config = DemoApi.oauthConfig()
          let tokenSet = await OAuthPkce.exchangeCode(config, c)
          let user = await OAuthPkce.fetchUserInfo(config, tokenSet.accessToken)
          setState(_ => LoggedIn(user))
        }
      | (_, Some(_), _) =>
        Console.error("OAuth callback state mismatch — possible CSRF attack. Aborting.")
      | _ => ()
      }
    }

    let value = {
      state,
      login,
      logout,
      handleCallback,
    }

    <ContextProvider value> {children} </ContextProvider>
  }
}

// When @cosmonexus/oauth-react is available, replace Provider above with:
// module Provider = {
//   @react.component
//   let make = (~children) => {
//     <OAuthReact.AuthProvider config={DemoApi.oauthConfig()}>
//       {children}
//     </OAuthReact.AuthProvider>
//   }
// }

let useAuth = () => React.useContext(context)
