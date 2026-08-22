import { createServer } from "node:http";
import { handleRequest } from "./handler.mjs";

const port = Number(process.env.PORT || 4000);

createServer(handleRequest).listen(port, () => {
	console.log(`GraphQL server running at http://localhost:${port}/graphql`);
	console.log(
		`OAuth endpoints at http://localhost:${port}/oauth/authorize and /oauth/token`,
	);
});
