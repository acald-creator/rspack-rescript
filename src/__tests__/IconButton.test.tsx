import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { IconButton } from "../components/IconButton/IconButton.bs.js";

describe("IconButton", () => {
	it("exposes an accessible name", () => {
		render(<IconButton.make label="New entry">+</IconButton.make>);
		expect(
			screen.getByRole("button", { name: "New entry" }),
		).toBeInTheDocument();
	});

	it("calls onClick", () => {
		const handleClick = vi.fn();
		render(
			<IconButton.make label="New entry" onClick={handleClick}>
				+
			</IconButton.make>,
		);
		fireEvent.click(screen.getByRole("button", { name: "New entry" }));
		expect(handleClick).toHaveBeenCalled();
	});

	it("is disabled when disabled", () => {
		render(
			<IconButton.make label="New entry" disabled={true}>
				+
			</IconButton.make>,
		);
		expect(screen.getByRole("button", { name: "New entry" })).toBeDisabled();
	});
});
