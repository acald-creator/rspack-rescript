import { handleRequest } from "../mock-server/handler.mjs";

export default function handler(req, res) {
	return handleRequest(req, res);
}
