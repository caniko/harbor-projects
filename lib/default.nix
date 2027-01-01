{harbor-meta, ...}: rec {
  packageTests = harbor-meta.lib.packageTests;
  timezone = harbor-meta.lib.timezone;
  checks = import ./checks.nix {};
  docs = import ./docs.nix {
    inherit packageTests;
    metaDevShell = harbor-meta.lib.devShell;
    inherit (checks) mkSummaryCheck;
  };

  inherit (docs) mkBookToml mkDocs mkSite mkDocsSite mkDocsDevShell;
  inherit (checks) mkSummaryCheck mkWebsiteMarkers;
}
