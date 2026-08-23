open Emotion.Css
open Emotion.Utils

module Chip = {
  @react.component
  let make = (
    ~active: bool=false,
    ~onClick: option<ReactEvent.Mouse.t => unit>=?,
    ~className: string="",
    ~children,
    (),
  ) => {
    let chipStyles = css({
      "display": "inline-flex",
      "alignItems": "center",
      "gap": "0.25rem",
      "padding": "0.25rem 0.5rem",
      "borderRadius": Border.getRadius("sm"),
      "border": `1px solid ${Color.border}`,
      "backgroundColor": active ? Color.bgElevated : Color.bgSecondary,
      "color": active ? Color.textPrimary : Color.textSecondary,
      "fontFamily": Theme.Theme.Typography.fontFamily["sans"],
      "fontSize": "0.75rem",
      "fontWeight": "500",
      "lineHeight": "1.4",
      "cursor": onClick->Option.isSome ? "pointer" : "default",
      "transition": Animate.getDuration("fast") ++ " ease-out",
      ":hover": {
        "color": Color.textPrimary,
        "backgroundColor": Color.bgElevated,
      },
    })

    switch onClick {
    | Some(handleClick) =>
      <button type_="button" onClick={handleClick} className={cx([chipStyles, className])}>
        {children}
      </button>
    | None => <span className={cx([chipStyles, className])}> {children} </span>
    }
  }
}
