open Emotion.Css
open Emotion.Utils

module Select = {
  type choice = {
    value: string,
    label: string,
  }

  type variant = [#default | #outlined | #flushed]

  let getVariantStyles = (variant: variant) => {
    switch variant {
    | #default =>
      css({
        "backgroundColor": Color.bgSecondary,
        "border": `1px solid ${Color.border}`,
        "borderRadius": Border.getRadius("md"),
      })
    | #outlined =>
      css({
        "backgroundColor": "transparent",
        "border": `2px solid ${Color.border}`,
        "borderRadius": Border.getRadius("md"),
      })
    | #flushed =>
      css({
        "backgroundColor": "transparent",
        "border": "none",
        "borderBottom": `2px solid ${Color.border}`,
        "borderRadius": "0",
        "paddingLeft": "0",
      })
    }
  }

  @react.component
  let make = (
    ~options: array<choice>,
    ~value: option<string>=?,
    ~onChange: option<ReactEvent.Form.t => unit>=?,
    ~placeholder: option<string>=?,
    ~variant: variant=#default,
    ~disabled: bool=false,
    ~ariaLabel: option<string>=?,
    ~id: option<string>=?,
    ~name: option<string>=?,
    ~className: string="",
    ()
  ) => {
    let selectClassName = cx([
      css({
        "width": "100%",
        "height": "2.5rem",
        "padding": "0 0.75rem",
        "fontFamily": "inherit",
        "fontSize": "1rem",
        "color": Color.textPrimary,
        "outline": "none",
        "appearance": "none",
        "backgroundImage": `linear-gradient(45deg, transparent 50%, ${Color.textSecondary} 50%), linear-gradient(135deg, ${Color.textSecondary} 50%, transparent 50%)`,
        "backgroundPosition": "calc(100% - 1.1rem) 1.05rem, calc(100% - 0.75rem) 1.05rem",
        "backgroundSize": "0.35rem 0.35rem, 0.35rem 0.35rem",
        "backgroundRepeat": "no-repeat",
        "cursor": "pointer",
        ":focus": {
          "borderColor": Color.primary,
          "boxShadow": Shadow.getFocusShadow("primary"),
        },
      }),
      getVariantStyles(variant),
      disabled ? css({"opacity": "0.5", "cursor": "not-allowed"}) : "",
      className,
    ])

    <select
      className={selectClassName}
      ?value
      ?onChange
      ?id
      ?name
      ?ariaLabel
      disabled={disabled}>
      {switch placeholder {
      | Some(text) =>
        <option value="" disabled=true>
          {React.string(text)}
        </option>
      | None => React.null
      }}
      {options
      ->Array.map(choice => {
        <option key={choice.value} value={choice.value}>
          {React.string(choice.label)}
        </option>
      })
      ->React.array}
    </select>
  }
}
