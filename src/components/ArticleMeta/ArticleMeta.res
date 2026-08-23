open Emotion.Css
open Emotion.Utils

module ArticleMeta = {
  @react.component
  let make = (
    ~author: option<string>=?,
    ~date: option<string>=?,
    ~location: option<string>=?,
    ~className: string="",
    (),
  ) => {
    let parts = [author, date, location]->Array.keepSome
    if Array.length(parts) == 0 {
      React.null
    } else {
      <div
        className={cx([
          css({
            "display": "flex",
            "flexWrap": "wrap",
            "alignItems": "center",
            "gap": "0.75rem",
            "marginBottom": "1.5rem",
            "paddingBottom": "1.5rem",
            "borderBottom": `1px solid ${Color.border}`,
            "fontFamily": Theme.Theme.Typography.fontFamily["sans"],
            "fontSize": "0.8125rem",
            "letterSpacing": "0.06em",
            "textTransform": "uppercase",
            "color": Color.textSecondary,
          }),
          className,
        ])}>
        {parts
        ->Array.mapWithIndex((part, index) => {
          <React.Fragment key={part ++ Int.toString(index)}>
            {index > 0
              ? <span ariaHidden=true> {React.string("·")} </span>
              : React.null}
            <span> {React.string(part)} </span>
          </React.Fragment>
        })
        ->React.array}
      </div>
    }
  }
}
