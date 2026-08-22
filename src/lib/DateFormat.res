let formatShort: string => string = %raw(`
  function(iso) {
    try {
      return new Date(iso).toLocaleDateString("en-US", {
        month: "short",
        day: "numeric",
        year: "numeric",
      });
    } catch (e) {
      return iso;
    }
  }
`)

let formatLong: string => string = %raw(`
  function(iso) {
    try {
      return new Date(iso).toLocaleDateString("en-US", {
        weekday: "long",
        month: "long",
        day: "numeric",
        year: "numeric",
      });
    } catch (e) {
      return iso;
    }
  }
`)
