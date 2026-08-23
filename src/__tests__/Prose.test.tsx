import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Prose } from "../components/Prose/Prose.bs.js";

describe("Prose", () => {
	it("renders a title and paragraph", () => {
		render(
			<Prose.make>
				<Prose.Title.make>The Architecture of Silence</Prose.Title.make>
				<Prose.Paragraph.make>
					Stillness in the early hours.
				</Prose.Paragraph.make>
			</Prose.make>,
		);
		expect(
			screen.getByRole("heading", { name: "The Architecture of Silence" }),
		).toBeInTheDocument();
		expect(
			screen.getByText("Stillness in the early hours."),
		).toBeInTheDocument();
	});
});
