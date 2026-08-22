try {
	const theme = localStorage.getItem("cnx-theme");
	if (theme === "light" || theme === "dark") {
		document.documentElement.setAttribute("data-theme", theme);
	}
} catch {
	// Ignore storage access errors (private mode, disabled cookies).
}
