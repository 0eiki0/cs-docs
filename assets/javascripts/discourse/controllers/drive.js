import Controller from "@ember/controller";

export default class DriveController extends Controller {
  queryParams = ["folder"];
  folder = null;
}
