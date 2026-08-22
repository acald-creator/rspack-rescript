open Emotion.Css
open Emotion.Utils

module Tabs = {
  type tab = {
    id: string,
    label: string,
    content: React.element,
  }

  @react.component
  let make = (
    ~tabs: array<tab>,
    ~value: option<string>=?,
    ~onChange: option<string => unit>=?,
    ~className: string="",
    ()
  ) => {
    let firstId = switch tabs[0] {
    | Some(tab) => tab.id
    | None => ""
    }
    let (internal, setInternal) = React.useState(() => firstId)
    let selected = switch value {
    | Some(id) => id
    | None => internal
    }

    let select = id => {
      setInternal(_ => id)
      switch onChange {
      | Some(fn) => fn(id)
      | None => ()
      }
    }

    let listStyles = css({
      "display": "flex",
      "gap": "0",
      "borderBottom": `1px solid ${Color.border}`,
      "overflowX": "auto",
    })

    let tabStyles = (~active) =>
      css({
        "appearance": "none",
        "background": "transparent",
        "border": "none",
        "borderBottom": active ? `2px solid ${Color.primary}` : "2px solid transparent",
        "color": active ? Color.textPrimary : Color.textSecondary,
        "cursor": "pointer",
        "fontFamily": "inherit",
        "fontSize": "0.75rem",
        "fontWeight": active ? "600" : "400",
        "letterSpacing": "0.08em",
        "textTransform": "uppercase",
        "padding": "0.85rem 1.1rem",
        "marginBottom": "-1px",
        "whiteSpace": "nowrap",
        ":focus-visible": {
          "outline": "none",
          "boxShadow": Shadow.getFocusShadow("primary"),
        },
      })

    let panel = tabs->Array.find(tab => tab.id === selected)

    <div className={className}>
      <div className={listStyles} role="tablist">
        {tabs
        ->Array.map(tab => {
          let active = tab.id === selected
          <button
            key={tab.id}
            type_="button"
            role="tab"
            id={"tab-" ++ tab.id}
            ariaSelected={active}
            ariaControls={"panel-" ++ tab.id}
            className={tabStyles(~active)}
            onClick={_ => select(tab.id)}>
            {React.string(tab.label)}
          </button>
        })
        ->React.array}
      </div>
      {switch panel {
      | Some(tab) =>
        <div
          role="tabpanel"
          id={"panel-" ++ tab.id}
          ariaLabelledby={"tab-" ++ tab.id}
          className={css({"paddingTop": "2rem"})}>
          {tab.content}
        </div>
      | None => React.null
      }}
    </div>
  }
}
