import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Chip } from "../components/Chip/Chip.bs.js";

describe("Chip", () => {
	it("renders a static tag", () => {
		render(<Chip.make>#design</Chip.make>);
		expect(screen.getByText("#design")).toBeInTheDocument();
		expect(screen.queryByRole("button")).not.toBeInTheDocument();
	});

	it("renders a button when clickable", () => {
		const handleClick = vi.fn();
		render(<Chip.make onClick={handleClick}>#thoughts</Chip.make>);
		fireEvent.click(screen.getByRole("button", { name: "#thoughts" }));
		expect(handleClick).toHaveBeenCalled();
	});
});
