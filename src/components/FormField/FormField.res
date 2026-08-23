open Emotion.Css
open Emotion.Utils

module FormField = {
  @react.component
  let make = (
    ~label: string,
    ~htmlFor: option<string>=?,
    ~hint: option<string>=?,
    ~error: option<string>=?,
    ~required: bool=false,
    ~hideLabel: bool=false,
    ~className: string="",
    ~children,
    (),
  ) => {
    let hintId = switch htmlFor {
    | Some(id) => Some(id ++ "-hint")
    | None => None
    }
    let errorId = switch htmlFor {
    | Some(id) => Some(id ++ "-error")
    | None => None
    }

    <div className={cx([css({"display": "flex", "flexDirection": "column", "gap": "0.4rem"}), className])}>
      <label
        htmlFor=?htmlFor
        className={cx([
          css({
            "fontFamily": Theme.Theme.Typography.fontFamily["sans"],
            "fontSize": "0.8125rem",
            "fontWeight": "500",
            "letterSpacing": "0.04em",
            "textTransform": "uppercase",
            "color": Color.textSecondary,
          }),
          hideLabel ? "sr-only" : "",
        ])}>
        {React.string(label)}
        {required
          ? <span className={css({"color": Color.primary, "marginLeft": "0.25rem"})}>
              {React.string("*")}
            </span>
          : React.null}
      </label>
      {children}
      {switch error {
      | Some(message) =>
        <p
          id=?errorId
          role="alert"
          className={css({
            "margin": "0",
            "fontSize": "0.8125rem",
            "color": Color.error,
          })}>
          {React.string(message)}
        </p>
      | None =>
        switch hint {
        | Some(message) =>
          <p
            id=?hintId
            className={css({
              "margin": "0",
              "fontSize": "0.8125rem",
              "color": Color.textSecondary,
            })}>
            {React.string(message)}
          </p>
        | None => React.null
        }
      }}
    </div>
  }
}
