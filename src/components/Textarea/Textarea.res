open Emotion.Css
open Emotion.Utils

module Textarea = {
  type variant = [#default | #filled | #outlined | #flushed | #editorial]
  type state = [#default | #error | #success | #warning]

  let baseStyles = css({
    "width": "100%",
    "fontFamily": "inherit",
    "fontSize": "1rem",
    "lineHeight": "1.6",
    "border": "none",
    "outline": "none",
    "resize": "vertical",
    "minHeight": "8rem",
    "transition": Animate.getDuration("fast") ++ " ease-out",
    "backgroundColor": "transparent",
  })

  let getVariantStyles = (variant: variant) => {
    switch variant {
    | #default =>
      css({
        "backgroundColor": Color.bgSecondary,
        "border": `1px solid ${Color.border}`,
        "borderRadius": Border.getRadius("md"),
        "color": Color.textPrimary,
        "padding": "0.75rem 0.875rem",
        ":focus": {
          "borderColor": Color.primary,
          "boxShadow": Shadow.getFocusShadow("primary"),
        },
      })
    | #filled =>
      css({
        "backgroundColor": Color.bgElevated,
        "border": "1px solid transparent",
        "borderRadius": Border.getRadius("md"),
        "color": Color.textPrimary,
        "padding": "0.75rem 0.875rem",
        ":focus": {
          "backgroundColor": Color.bgSecondary,
          "borderColor": Color.primary,
          "boxShadow": Shadow.getFocusShadow("primary"),
        },
      })
    | #outlined =>
      css({
        "backgroundColor": "transparent",
        "border": `2px solid ${Color.border}`,
        "borderRadius": Border.getRadius("md"),
        "color": Color.textPrimary,
        "padding": "0.75rem 0.875rem",
        ":focus": {
          "borderColor": Color.primary,
          "boxShadow": Shadow.getFocusShadow("primary"),
        },
      })
    | #flushed =>
      css({
        "backgroundColor": "transparent",
        "border": "none",
        "borderBottom": `2px solid ${Color.border}`,
        "borderRadius": "0",
        "color": Color.textPrimary,
        "padding": "0.5rem 0",
        ":focus": {
          "borderBottomColor": Color.primary,
        },
      })
    | #editorial =>
      css({
        "minHeight": "24rem",
        "resize": "none",
        "backgroundColor": "transparent",
        "border": "none",
        "borderRadius": Border.getRadius("sm"),
        "padding": "0.2rem",
        "marginInline": "-0.2rem",
        "color": Color.textPrimary,
        "fontFamily": Theme.Theme.Typography.fontFamily["serif"],
        "fontSize": "1.2rem",
        "lineHeight": "1.8",
        ":focus": {
          "backgroundColor": Color.bgSecondary,
        },
      })
    }
  }

  let getStateStyles = (state: state) => {
    switch state {
    | #default => ""
    | #error => css({"borderColor": Color.error})
    | #success => css({"borderColor": Color.success})
    | #warning => css({"borderColor": Color.warning})
    }
  }

  @react.component
  let make = (
    ~variant: variant=#default,
    ~state: state=#default,
    ~disabled: bool=false,
    ~readOnly: bool=false,
    ~placeholder: option<string>=?,
    ~value: option<string>=?,
    ~defaultValue: option<string>=?,
    ~onChange: option<ReactEvent.Form.t => unit>=?,
    ~onFocus: option<ReactEvent.Focus.t => unit>=?,
    ~onBlur: option<ReactEvent.Focus.t => unit>=?,
    ~className: string="",
    ~ariaLabel: option<string>=?,
    ~id: option<string>=?,
    ~name: option<string>=?,
    ~rows: int=6,
    ~required: bool=false,
    ~maxLength: option<int>=?,
    ()
  ) => {
    let textareaClassName = cx([
      baseStyles,
      getVariantStyles(variant),
      getStateStyles(state),
      css({
        "::placeholder": {"color": Color.placeholder, "opacity": "1"},
      }),
      disabled ? css({"opacity": "0.5", "cursor": "not-allowed"}) : "",
      className,
    ])

    <textarea
      className={textareaClassName}
      rows={rows}
      ?placeholder
      ?value
      ?defaultValue
      ?onChange
      ?onFocus
      ?onBlur
      ?id
      ?name
      disabled={disabled}
      readOnly={readOnly}
      ?ariaLabel
      required={required}
      ?maxLength
    />
  }
}
