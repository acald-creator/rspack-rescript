%%raw(`import "@cosmonexus/design-tokens/css"`)
%%raw(`import "@cosmonexus/design-tokens/css/light"`)
%%raw(`import "@cosmonexus/design-tokens/css/dark"`)
%%raw(`import "./styles/theme-light.css"`)

open App

GlobalStyles.initialize()

ReactDOM.querySelector("#root")
->Belt.Option.getExn
->ReactDOM.Client.createRoot
->ReactDOM.Client.Root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
