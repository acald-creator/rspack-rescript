open Emotion.Css

module Stack = {
  type direction = [#vertical | #horizontal]
  type gap = [#1 | #2 | #3 | #4 | #5 | #6 | #8]
  type align = [#start | #center | #end | #stretch]
  type justify = [#start | #center | #end | #between]

  let gapValue = (gap: gap) => {
    switch gap {
    | #1 => "0.25rem"
    | #2 => "0.5rem"
    | #3 => "0.75rem"
    | #4 => "1rem"
    | #5 => "1.25rem"
    | #6 => "1.5rem"
    | #8 => "2rem"
    }
  }

  let alignValue = (align: align) => {
    switch align {
    | #start => "flex-start"
    | #center => "center"
    | #end => "flex-end"
    | #stretch => "stretch"
    }
  }

  let justifyValue = (justify: justify) => {
    switch justify {
    | #start => "flex-start"
    | #center => "center"
    | #end => "flex-end"
    | #between => "space-between"
    }
  }

  @react.component
  let make = (
    ~direction: direction=#vertical,
    ~gap: gap=#4,
    ~align: align=#stretch,
    ~justify: justify=#start,
    ~wrap: bool=false,
    ~className: string="",
    ~children,
    (),
  ) => {
    <div
      className={cx([
        css({
          "display": "flex",
          "flexDirection": direction == #horizontal ? "row" : "column",
          "gap": gapValue(gap),
          "alignItems": alignValue(align),
          "justifyContent": justifyValue(justify),
          "flexWrap": wrap ? "wrap" : "nowrap",
        }),
        className,
      ])}>
      {children}
    </div>
  }
}
