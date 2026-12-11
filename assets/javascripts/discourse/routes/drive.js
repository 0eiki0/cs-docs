import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";
import { i18n } from "discourse-i18n";

export default class DriveRoute extends DiscourseRoute {
  queryParams = { folder: { refreshModel: true } };

  model(params) {
    return ajax(`/drive/folders/${params.folder || "root"}.json`);
  }

  titleToken() {
    return i18n("file_drive.title");
  }
}
