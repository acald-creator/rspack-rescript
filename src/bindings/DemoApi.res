@val external apiBaseEnv: string = "process.env.API_BASE"
@val external graphqlEndpointEnv: string = "process.env.GRAPHQL_ENDPOINT"
@val external oauthClientId: string = "process.env.OAUTH_CLIENT_ID"

let windowOrigin: unit => string = %raw(`
  function() {
    return typeof window !== "undefined" && window.location
      ? window.location.origin
      : "http://localhost:8080";
  }
`)

let apiBase = () =>
  switch apiBaseEnv {
  | "" => windowOrigin()
  | base => base
  }

let graphqlEndpoint = () =>
  switch graphqlEndpointEnv {
  | "" => apiBase() ++ "/graphql"
  | url => url
  }

let oauthConfig = (): OAuthPkce.config => {
  let base = apiBase()
  {
    clientId: oauthClientId,
    redirectUri: windowOrigin() ++ "/callback",
    authorizeUrl: base ++ "/oauth/authorize",
    tokenUrl: base ++ "/oauth/token",
    userInfoUrl: base ++ "/oauth/userinfo",
    scopes: ["openid", "profile", "email"],
  }
}
