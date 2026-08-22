let fromBody = (body: string, ~limit=180) => {
  let compact =
    body
    ->String.replaceAll("\n", " ")
    ->String.trim

  if compact->String.length <= limit {
    compact
  } else {
    let cut = compact->String.slice(~start=0, ~end=limit)
    switch cut->String.lastIndexOfOpt(" ") {
    | None => cut ++ "…"
    | Some(index) => cut->String.slice(~start=0, ~end=index) ++ "…"
    }
  }
}

let paragraphs = (body: string) =>
  body
  ->String.split("\n")
  ->Array.map(String.trim)
  ->Array.filter(part => part !== "")
