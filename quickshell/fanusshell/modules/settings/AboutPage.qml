// Sürüm ve güncelleme: en son GitHub release'ini denetler, istenirse kurar.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services

Page {
    id: page
    title: I18n.t("Hakkında", "About")

    readonly property string fanusshell: Quickshell.env("HOME") + "/.local/bin/fanusshell"
    property string version: ""
    property string latest: ""
    // idle | checking | available | current | offline | updating | done | failed
    property string phase: "idle"
    property string message: ""

    readonly property bool busy: phase === "checking" || phase === "updating"

    function check() {
        if (busy)
            return;
        phase = "checking";
        checker.running = true;
    }

    function update() {
        if (phase !== "available")
            return;
        phase = "updating";
        updater.running = true;
    }

    Process {
        command: [page.fanusshell, "update", "version"]
        running: true
        stdout: StdioCollector { onStreamFinished: page.version = text.trim() }
    }

    Process {
        id: checker
        command: [page.fanusshell, "update", "check"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const r = JSON.parse(text);
                    page.version = r.current;
                    page.latest = r.latest;
                    page.phase = r.state;
                } catch (e) {
                    page.phase = "offline";
                }
            }
        }
    }

    // Güncelleme kabuğu yeniden yükleyebilir; pencere o zaman kapanabilir.
    Process {
        id: updater
        command: [page.fanusshell, "update"]
        stderr: StdioCollector { id: errors }
        onExited: code => {
            page.message = errors.text.trim();
            page.phase = code === 0 ? "done" : "failed";
        }
    }

    Card {
        SettingRow {
            icon: "info"
            title: "Fanusshell"
            subtitle: page.version !== "" ? I18n.t("Sürüm ", "Version ") + page.version : ""
        }
    }

    Card {
        SettingRow {
            icon: page.phase === "failed" || page.phase === "offline" ? "error" : "system_update"
            title: ({
                idle: I18n.t("Güncellemeler", "Updates"),
                checking: I18n.t("Denetleniyor…", "Checking…"),
                available: I18n.t("Yeni sürüm: ", "New version: ") + page.latest,
                current: I18n.t("Güncelsin", "You are up to date"),
                offline: I18n.t("GitHub'a ulaşılamadı", "Could not reach GitHub"),
                updating: I18n.t("Güncelleniyor…", "Updating…"),
                done: I18n.t("Güncellendi", "Updated"),
                failed: I18n.t("Güncelleme başarısız", "Update failed")
            })[page.phase]
            subtitle: ({
                idle: I18n.t("En son sürümü GitHub'dan denetler", "Looks for the latest release on GitHub"),
                checking: "",
                available: I18n.t("Önce yedek alınır; geri dönmek için: fanusshell restore", "A backup is made first; to go back: fanusshell restore"),
                current: I18n.t("Sürüm ", "Version ") + page.version,
                offline: I18n.t("İnternet bağlantını kontrol et", "Check your internet connection"),
                updating: I18n.t("Kabuk birkaç saniye içinde yeniden yüklenecek", "The shell will reload in a few seconds"),
                done: I18n.t("Yeni sürüm yüklendi", "The new version is installed"),
                failed: page.message
            })[page.phase]

            Chip {
                visible: page.phase === "available"
                filled: true
                icon: "download"
                text: I18n.t("Güncelle", "Update")
                onClicked: page.update()
            }

            Chip {
                visible: page.phase === "idle" || page.phase === "current" || page.phase === "offline" || page.phase === "failed"
                text: I18n.t("Denetle", "Check")
                onClicked: {
                    if (page.phase === "failed")
                        page.phase = "idle";
                    page.check();
                }
            }
        }
    }
}
