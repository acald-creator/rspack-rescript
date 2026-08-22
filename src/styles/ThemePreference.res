type theme = [#light | #dark]

let storageKey = "cnx-theme"

let readStored: string => Nullable.t<string> = %raw(`
  function(key) {
    try { return localStorage.getItem(key); }
    catch (e) { return null; }
  }
`)

let writeStored: (string, string) => unit = %raw(`
  function(key, theme) {
    try { localStorage.setItem(key, theme); }
    catch (e) {}
  }
`)

let setDataTheme: string => unit = %raw(`
  function(theme) {
    document.documentElement.setAttribute("data-theme", theme);
  }
`)

let toValue = (theme: theme) =>
  switch theme {
  | #dark => "dark"
  | #light => "light"
  }

let apply = (theme: theme) => {
  let value = toValue(theme)
  setDataTheme(value)
  writeStored(storageKey, value)
}

let fromValue = (value: string) =>
  switch value {
  | "light" => #light
  | _ => #dark
  }

let initial = () =>
  switch readStored(storageKey)->Nullable.toOption {
  | Some(value) => fromValue(value)
  | None => #dark
  }

let toggle = (theme: theme) =>
  switch theme {
  | #dark => #light
  | #light => #dark
  }
