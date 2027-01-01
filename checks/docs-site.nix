{
  pkgs,
  harbor,
}: let
  templateDocs = ../templates/default/docs;
  landing = pkgs.runCommand "docs-site-fixture-landing" {} ''
    mkdir -p "$out"
    printf '<a href="/docs/">Docs</a>\n' > "$out/index.html"
  '';
  # The fixture accepts exactly the arguments the older plinth
  # mkProjectSite takes, so passing an optional brokerCss when it is null
  # fails evaluation.
  projectSiteLib.mkProjectSite = {
    pname,
    version,
    domain,
    configPath,
    staticPaths,
    docsPackage,
  }:
    pkgs.runCommand "docs-site-fixture-site" {} ''
      mkdir -p "$out/docs"
      cp ${landing}/index.html "$out/index.html"
      cp -r --no-preserve=mode ${docsPackage}/. "$out/docs/"
      printf '%s\n' ${pkgs.lib.escapeShellArg domain} > "$out/.domains"
    '';
  docsSite = harbor.mkDocsSite {
    inherit pkgs projectSiteLib;
    pname = "fixture";
    domain = "fixture.invalid";
    configPath = ../templates/default/docs/book.toml;
    src = templateDocs;
  };
  # Consumers such as harbor-meta import lib/docs.nix with only
  # packageTests and metaDevShell; keep that call contract working.
  directImport = import ../lib/docs.nix {
    packageTests = {};
    metaDevShell = {};
  };
in
  assert builtins.isFunction directImport.mkDocsDevShell;
    pkgs.runCommand "harbor-projects-docs-site" {} ''
      test -e ${docsSite.docs}
      test -e ${docsSite.site}
      test -e ${docsSite.checks.docs}
      test -e ${docsSite.checks.docs-summary}
      test -e ${docsSite.checks.docs-site}
      touch "$out"
    ''
