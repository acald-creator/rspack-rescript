import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Link } from "../components/Link/Link.bs.js";

describe("Link", () => {
	it("renders an accessible link", () => {
		render(<Link.make href="/posts">All posts</Link.make>);
		expect(screen.getByRole("link", { name: "All posts" })).toHaveAttribute(
			"href",
			"/posts",
		);
	});

	it("opens external links in a new tab", () => {
		render(
			<Link.make href="https://example.com" newTab={true}>
				Source
			</Link.make>,
		);
		const link = screen.getByRole("link", { name: "Source" });
		expect(link).toHaveAttribute("target", "_blank");
		expect(link).toHaveAttribute("rel", "noreferrer");
	});

	it("prevents default navigation for in-app links", () => {
		render(<Link.make href="/about">About</Link.make>);
		const link = screen.getByRole("link", { name: "About" });
		const event = new MouseEvent("click", { bubbles: true, cancelable: true });
		const prevent = vi.spyOn(event, "preventDefault");
		fireEvent(link, event);
		expect(prevent).toHaveBeenCalled();
	});
});
