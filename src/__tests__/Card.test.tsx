import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Card } from "../components/Card/Card.bs.js";

describe("Card", () => {
	it("renders children", () => {
		render(<Card.make>Card content</Card.make>);
		expect(screen.getByText("Card content")).toBeInTheDocument();
	});

	it("renders Header, Body, and Footer sub-components", () => {
		render(
			<Card.make>
				<Card.Header.make>Title</Card.Header.make>
				<Card.Body.make>Content</Card.Body.make>
				<Card.Footer.make>Actions</Card.Footer.make>
			</Card.make>,
		);
		expect(screen.getByText("Title")).toBeInTheDocument();
		expect(screen.getByText("Content")).toBeInTheDocument();
		expect(screen.getByText("Actions")).toBeInTheDocument();
	});

	it("calls onClick when interactive", () => {
		const handleClick = vi.fn();
		render(
			<Card.make interactive={true} onClick={handleClick}>
				Clickable
			</Card.make>,
		);
		fireEvent.click(screen.getByText("Clickable"));
		expect(handleClick).toHaveBeenCalledOnce();
	});
});
