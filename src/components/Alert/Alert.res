open Emotion.Css
open Emotion.Utils

module Alert = {
  type variant = [#info | #success | #warning | #error]

  @react.component
  let make = (
    ~variant: variant=#info,
    ~title: option<string>=?,
    ~className: string="",
    ~children,
    ()
  ) => {
    let palette = switch variant {
    | #info => (NovaEmotion.theme.color.accentBg, Color.info, Color.primary)
    | #success => (NovaEmotion.theme.color.successBg, Color.success, Color.success)
    | #warning => (NovaEmotion.theme.color.warningBg, Color.warning, NovaEmotion.theme.color.warningBorder)
    | #error => (NovaEmotion.theme.color.errorBg, Color.error, NovaEmotion.theme.color.errorBorder)
    }

    let (background, color, border) = palette
    let role = switch variant {
    | #success | #info => "status"
    | #warning | #error => "alert"
    }

    let alertClassName = cx([
      css({
        "display": "flex",
        "flexDirection": "column",
        "gap": "0.25rem",
        "padding": "0.875rem 1rem",
        "borderRadius": Border.getRadius("md"),
        "border": `1px solid ${border}`,
        "backgroundColor": background,
        "color": color,
        "fontSize": "0.875rem",
        "lineHeight": "1.5",
      }),
      className,
    ])

    <div className={alertClassName} role={role}>
      {switch title {
      | Some(text) =>
        <strong className={css({"fontWeight": "600", "letterSpacing": "0.02em"})}>
          {React.string(text)}
        </strong>
      | None => React.null
      }}
      <div> {children} </div>
    </div>
  }
}
