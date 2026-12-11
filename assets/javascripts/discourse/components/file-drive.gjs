import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { fn, hash } from "@ember/helper";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { LinkTo } from "@ember/routing";
import { service } from "@ember/service";
import DButton from "discourse/components/d-button";
import icon from "discourse/helpers/d-icon";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import { i18n } from "discourse-i18n";

const ICONS = {
  pdf: "file-pdf",
  zip: "file-zipper",
  rar: "file-zipper",
  "7z": "file-zipper",
  gz: "file-zipper",
  png: "file-image",
  jpg: "file-image",
  jpeg: "file-image",
  gif: "file-image",
  webp: "file-image",
  svg: "file-image",
  doc: "file-word",
  docx: "file-word",
  odt: "file-word",
  xls: "file-excel",
  xlsx: "file-excel",
  ods: "file-excel",
  csv: "file-excel",
  mp3: "file-audio",
  wav: "file-audio",
  ogg: "file-audio",
  mp4: "file-video",
  mov: "file-video",
  webm: "file-video",
};

function fileIcon(extension) {
  return ICONS[(extension || "").toLowerCase()] || "file";
}

function formatSize(bytes) {
  if (!bytes && bytes !== 0) {
    return "–";
  }
  const units = ["B", "KB", "MB", "GB"];
  let size = bytes;
  let unit = 0;
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024;
    unit++;
  }
  return `${size.toLocaleString(undefined, {
    maximumFractionDigits: unit === 0 ? 0 : 1,
  })} ${units[unit]}`;
}

function formatDate(value) {
  return value ? new Date(value).toLocaleDateString() : "";
}

export default class FileDrive extends Component {
  @service router;
  @service dialog;

  @tracked showNewFolder = false;
  @tracked newFolderName = "";
  @tracked uploadingName = null;

  get currentFolderId() {
    return this.args.data.folder?.id;
  }

  get isEmpty() {
    return !this.args.data.folders.length && !this.args.data.files.length;
  }

  @action
  toggleNewFolder() {
    this.showNewFolder = !this.showNewFolder;
    this.newFolderName = "";
  }

  @action
  updateFolderName(event) {
    this.newFolderName = event.target.value;
  }

  @action
  async createFolder(event) {
    event.preventDefault();
    const name = this.newFolderName.trim();
    if (!name) {
      return;
    }
    try {
      await ajax("/drive/folders.json", {
        type: "POST",
        data: { name, parent_id: this.currentFolderId },
      });
      this.showNewFolder = false;
      this.newFolderName = "";
      this.router.refresh();
    } catch (e) {
      popupAjaxError(e);
    }
  }

  @action
  async uploadFiles(event) {
    const files = [...event.target.files];
    event.target.value = "";
    if (!files.length) {
      return;
    }
    try {
      for (const file of files) {
        this.uploadingName = file.name;
        const data = new FormData();
        data.append("file", file);
        if (this.currentFolderId) {
          data.append("folder_id", this.currentFolderId);
        }
        await ajax("/drive/files.json", {
          type: "POST",
          data,
          processData: false,
          contentType: false,
        });
      }
    } catch (e) {
      popupAjaxError(e);
    } finally {
      this.uploadingName = null;
      this.router.refresh();
    }
  }

  @action
  deleteFile(file) {
    this.dialog.yesNoConfirm({
      message: i18n("file_drive.confirm_delete_file", { name: file.name }),
      didConfirm: async () => {
        try {
          await ajax(`/drive/files/${file.id}.json`, { type: "DELETE" });
          this.router.refresh();
        } catch (e) {
          popupAjaxError(e);
        }
      },
    });
  }

  @action
  deleteFolder(folder) {
    this.dialog.yesNoConfirm({
      message: i18n("file_drive.confirm_delete_folder", { name: folder.name }),
      didConfirm: async () => {
        try {
          await ajax(`/drive/folders/${folder.id}.json`, { type: "DELETE" });
          this.router.refresh();
        } catch (e) {
          popupAjaxError(e);
        }
      },
    });
  }

  <template>
    <div class="file-drive">
      <div class="file-drive__header">
        <nav class="file-drive__breadcrumbs">
          <LinkTo @route="drive" @query={{hash folder=null}}>
            {{icon "house"}}
            {{i18n "file_drive.title"}}
          </LinkTo>
          {{#each @data.breadcrumbs as |crumb|}}
            <span class="file-drive__sep">/</span>
            <LinkTo @route="drive" @query={{hash folder=crumb.id}}>
              {{crumb.name}}
            </LinkTo>
          {{/each}}
        </nav>

        {{#if @data.can_manage}}
          <div class="file-drive__actions">
            <DButton
              @icon="folder-plus"
              @label="file_drive.new_folder"
              @action={{this.toggleNewFolder}}
              class="btn-default"
            />
            <label
              class="btn btn-primary btn-icon-text file-drive__upload
                {{if this.uploadingName 'disabled'}}"
            >
              {{icon "upload"}}
              <span>
                {{#if this.uploadingName}}
                  {{i18n "file_drive.uploading" name=this.uploadingName}}
                {{else}}
                  {{i18n "file_drive.upload"}}
                {{/if}}
              </span>
              <input
                type="file"
                multiple
                hidden
                disabled={{this.uploadingName}}
                {{on "change" this.uploadFiles}}
              />
            </label>
          </div>
        {{/if}}
      </div>

      {{#if this.showNewFolder}}
        <form class="file-drive__new-folder" {{on "submit" this.createFolder}}>
          <input
            type="text"
            maxlength="100"
            placeholder={{i18n "file_drive.folder_name"}}
            value={{this.newFolderName}}
            {{on "input" this.updateFolderName}}
          />
          <button type="submit" class="btn btn-primary">
            {{i18n "file_drive.create"}}
          </button>
          <DButton
            @label="file_drive.cancel"
            @action={{this.toggleNewFolder}}
            class="btn-flat"
          />
        </form>
      {{/if}}

      {{#if this.isEmpty}}
        <p class="file-drive__empty">{{i18n "file_drive.empty"}}</p>
      {{else}}
        <table class="file-drive__table">
          <thead>
            <tr>
              <th>{{i18n "file_drive.col_name"}}</th>
              <th class="file-drive__size">{{i18n "file_drive.col_size"}}</th>
              <th class="file-drive__date">{{i18n "file_drive.col_date"}}</th>
              <th></th>
            </tr>
          </thead>
          <tbody>
            {{#each @data.folders as |folder|}}
              <tr class="file-drive__row file-drive__row--folder">
                <td class="file-drive__name">
                  <LinkTo @route="drive" @query={{hash folder=folder.id}}>
                    {{icon "folder"}}
                    {{folder.name}}
                  </LinkTo>
                </td>
                <td class="file-drive__size">–</td>
                <td class="file-drive__date">{{formatDate folder.created_at}}</td>
                <td class="file-drive__row-actions">
                  {{#if @data.can_manage}}
                    <DButton
                      @icon="trash-can"
                      @title="file_drive.delete"
                      @action={{fn this.deleteFolder folder}}
                      class="btn-flat"
                    />
                  {{/if}}
                </td>
              </tr>
            {{/each}}
            {{#each @data.files as |file|}}
              <tr class="file-drive__row">
                <td class="file-drive__name">
                  <a href={{file.url}} download={{file.name}}>
                    {{icon (fileIcon file.extension)}}
                    {{file.name}}
                  </a>
                </td>
                <td class="file-drive__size">{{formatSize file.size}}</td>
                <td class="file-drive__date">
                  {{formatDate file.created_at}}
                  {{#if file.username}}
                    <span class="file-drive__user">· {{file.username}}</span>
                  {{/if}}
                </td>
                <td class="file-drive__row-actions">
                  <a
                    class="btn btn-flat no-text btn-icon"
                    href={{file.url}}
                    download={{file.name}}
                    title={{i18n "file_drive.download"}}
                  >
                    {{icon "download"}}
                  </a>
                  {{#if @data.can_manage}}
                    <DButton
                      @icon="trash-can"
                      @title="file_drive.delete"
                      @action={{fn this.deleteFile file}}
                      class="btn-flat"
                    />
                  {{/if}}
                </td>
              </tr>
            {{/each}}
          </tbody>
        </table>
      {{/if}}
    </div>
  </template>
}
