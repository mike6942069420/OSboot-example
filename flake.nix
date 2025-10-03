{
  description = "C dev shell for bare metal OS development";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
  };

  outputs = { self, nixpkgs }: 
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      cross = pkgs.pkgsCross.x86_64-embedded;
    in {
      devShells.${system}.default = pkgs.mkShell {
        name = "dev-shell";

        buildInputs = with pkgs; [
          # random ci/cd tools
          bashInteractive
          coreutils
          gnumake
          git

          # testing the OS
          qemu
          grub2
          libisoburn

          # C development tools
          cross.stdenv.cc
          gdb
          nasm
      
          (writeShellScriptBin "qemu-system-x86_64-uefi" ''
            qemu-system-x86_64 \
              -bios ${OVMF.fd}/FV/OVMF.fd \
              "$@"
          '')
        ];


        # Setup environment to use musl target by default
        shellHook = ''
          echo "Using cross-compiler: ${cross.stdenv.cc.cc}"
        '';

        NIXPKGS_ALLOW_UNSUPPORTED_SYSTEM = "1";
      };

      devShell.${system} = self.devShells.${system}.default;
    };
}
