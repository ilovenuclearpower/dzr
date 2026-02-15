{
  description = "Command line deezer.com player";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          runtimeDeps = with pkgs; [ curl jq dialog openssl mpv ];
        in
        {
          dzr = pkgs.stdenv.mkDerivation {
            pname = "dzr";
            version = "unstable-${self.shortRev or self.dirtyShortRev or "unknown"}";

            src = ./.;

            nativeBuildInputs = [ pkgs.makeWrapper ];

            dontBuild = true;

            installPhase = ''
              runHook preInstall

              mkdir -p $out/libexec/dzr $out/bin

              # Install scripts to libexec to preserve $0-based sibling resolution
              # (dzr calls $0-url, $0-dec etc. to find companion scripts)
              install -m755 dzr dzr-dec dzr-id3 dzr-srt dzr-url $out/libexec/dzr/

              # Create wrappers in bin that set PATH and exec the libexec scripts
              for f in dzr dzr-dec dzr-id3 dzr-srt dzr-url; do
                makeWrapper $out/libexec/dzr/$f $out/bin/$f \
                  --prefix PATH : ${pkgs.lib.makeBinPath runtimeDeps}
              done

              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "Command line deezer.com player";
              homepage = "https://github.com/yne/dzr";
              license = licenses.unlicense;
              platforms = platforms.unix;
              mainProgram = "dzr";
            };
          };

          default = self.packages.${system}.dzr;
        }
      );

};
}
