import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { ArticleMeta } from "../components/ArticleMeta/ArticleMeta.bs.js";

describe("ArticleMeta", () => {
	it("renders author and date", () => {
		render(
			<ArticleMeta.make author="Alice Chen" date="Sunday, August 23, 2026" />,
		);
		expect(screen.getByText("Alice Chen")).toBeInTheDocument();
		expect(screen.getByText("Sunday, August 23, 2026")).toBeInTheDocument();
	});

	it("renders nothing without parts", () => {
		const { container } = render(<ArticleMeta.make />);
		expect(container).toBeEmptyDOMElement();
	});
});
