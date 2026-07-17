import {
  legalPageResponse,
  supportPage,
} from "../src/public/legalPages";

export default {
  fetch(request: Request): Response {
    return legalPageResponse(request, supportPage);
  },
};
