"use strict";

const strings = {
  en: {
    summary: "Inspect scoring sheets, estimate rater severity, and compare rating designs.",
    install: "Install", release: "Release notes", loading: "Reading your JASP version…",
    steps: "In JASP Desktop 0.99.0, open Preferences → Advanced, enable Developer mode, and paste this address in Module library URL.",
    next: "Open + in the analysis ribbon and click Install. If the library is hidden, enable Check for updates in Preferences → Interface. To return to the standard library, enter https://module-library.jasp-stats.org/ in the same setting.",
    outside: "Use this address inside JASP to install the module.",
    installed: "This version is installed. Open Many-Facet Rasch in the analysis ribbon.",
    different: "A different version is already installed. Check the release notes before changing versions.",
    unavailable: "A verified download is not available for this JASP version and platform.",
    error: "The catalog could not be loaded. Reopen the module library to try again."
  },
  ja: {
    summary: "採点票を点検し、評価者の厳しさを推定して、採点計画を比較できます。",
    install: "インストール", release: "リリース情報", loading: "JASP のバージョンを確認しています…",
    steps: "JASP Desktop 0.99.0 の「設定 → 詳細」で Developer mode を有効にし、Module library URL に次のアドレスを貼り付けます。",
    next: "分析画面右上の「＋」を開き、「インストール」を押します。ライブラリが表示されない場合は「設定 → インターフェース」で「更新を確認」を有効にしてください。標準のライブラリに戻すには、同じ設定に https://module-library.jasp-stats.org/ を入力してください。",
    outside: "JASP でこのアドレスを指定すると、モジュールをインストールできます。",
    installed: "この版はインストール済みです。分析メニューの「多相ラッシュ」を開いてください。",
    different: "別の版がインストールされています。変更する前にリリース情報を確認してください。",
    unavailable: "この JASP バージョンと環境用の検証済み配布物はありません。",
    error: "カタログを読み込めませんでした。モジュールライブラリを開き直してください。"
  }
};
const byId = id => document.getElementById(id);

function localize(language) {
  const lang = String(language || navigator.language).startsWith("ja") ? "ja" : "en";
  document.documentElement.lang = lang;
  const words = strings[lang];
  for (const id of ["summary", "install", "release", "steps", "next"]) byId(id).textContent = words[id];
  return words;
}

async function initialize() {
  const initial = localize(navigator.language);
  if (!window.qt?.webChannelTransport) {
    byId("status").textContent = initial.outside;
    byId("instructions").hidden = false;
    return;
  }
  byId("status").textContent = initial.loading;
  const response = await fetch("./index.json", {cache: "no-cache"});
  if (!response.ok) throw new Error("Catalog request failed");
  const [entry] = await response.json();
  const release = entry.releases[0];
  new QWebChannel(window.qt.webChannelTransport, channel => {
    const store = channel.objects.moduleStore;
    const render = info => {
      const words = localize(info.language);
      const action = byId("install");
      action.hidden = true;
      action.removeAttribute("href");
      const version = String(info.version).replace(/-release(?:\.\d+)?$/, "");
      const normalized = version.split(".").length === 2 ? version + ".0" : version;
      const asset = release.assets.find(item => item.architecture === info.arch);
      const installed = info.installedModules?.[entry.id];
      byId("version").textContent = `jaspMfrmr ${release.version} · JASP ${info.version} · ${info.arch}`;
      if (normalized !== release.jaspVersionRange || !asset) byId("status").textContent = words.unavailable;
      else if (installed) {
        const sameVersion = installed === release.version || installed === release.version + "-release.0";
        byId("status").textContent = sameVersion ? words.installed : words.different;
      }
      else {
        byId("status").textContent = "";
        action.href = asset.downloadUrl;
        action.hidden = false;
      }
    };
    store.info(render);
    store.environmentInfoChanged.connect(render);
  });
}
initialize().catch(() => { byId("status").textContent = localize(navigator.language).error; });