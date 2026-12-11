import { withPluginApi } from "discourse/lib/plugin-api";
import { i18n } from "discourse-i18n";

export default {
  name: "file-drive",

  initialize(container) {
    const siteSettings = container.lookup("service:site-settings");
    if (!siteSettings.file_drive_enabled) {
      return;
    }

    withPluginApi("1.8.0", (api) => {
      api.addCommunitySectionLink(
        (BaseSectionLink) =>
          class FileDriveSectionLink extends BaseSectionLink {
            get name() {
              return "file-drive";
            }
            get route() {
              return "drive";
            }
            get title() {
              return i18n("file_drive.title");
            }
            get text() {
              return i18n("file_drive.title");
            }
            get defaultPrefixValue() {
              return "folder";
            }
            get shouldDisplay() {
              return !!this.currentUser?.can_view_file_drive;
            }
          }
      );
    });
  },
};
