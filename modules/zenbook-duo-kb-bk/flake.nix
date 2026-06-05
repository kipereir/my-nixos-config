{
  description = "ASUS Zenbook Duo Keyboard Backlight Utility";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
    in
    {
      packages = forAllSystems (pkgs: {
        default =
          let
            source = pkgs.writeText "main.c" ''
              #include <stdio.h>
              #include <stdlib.h>
              #include <libusb-1.0/libusb.h>

              #define VENDOR_ID  0x0b05
              #define PRODUCT_ID 0x1b2c
              #define REPORT_ID  0x5A
              #define WVALUE     0x035A
              #define WINDEX     4
              #define WLENGTH    16

              int main(int argc, char *argv[]) {
                  libusb_context *ctx = NULL;
                  libusb_device_handle *dev_handle = NULL;
                  int r;

                  r = libusb_init(&ctx);
                  if (r < 0) {
                      fprintf(stderr, "Failed to initialize libusb: %d\n", r);
                      return 1;
                  }

                  dev_handle = libusb_open_device_with_vid_pid(ctx, VENDOR_ID, PRODUCT_ID);
                  if (!dev_handle) {
                      fprintf(stderr, "Device not found (VID: 0x%04X, PID: 0x%04X)\n", VENDOR_ID, PRODUCT_ID);
                      libusb_exit(ctx);
                      return 1;
                  }

                  // Detach kernel driver if necessary
                  if (libusb_kernel_driver_active(dev_handle, WINDEX) == 1) {
                      r = libusb_detach_kernel_driver(dev_handle, WINDEX);
                      if (r != 0) {
                          fprintf(stderr, "Could not detach kernel driver: %d\n", r);
                          libusb_close(dev_handle);
                          libusb_exit(ctx);
                          return 1;
                      }
                  }

                  // Prepare the data packet
                  unsigned char data[WLENGTH] = {0};
                  data[0] = REPORT_ID;
                  data[1] = 0xBA;
                  data[2] = 0xC5;
                  data[3] = 0xC4;
                  data[4] = (unsigned char) 0;

                  // Send the control transfer
                  int transferred = libusb_control_transfer(
                      dev_handle,
                      0xA1,       // bmRequestType: Host to Device | Class | Interface
                      0x01,       // bRequest: GET_REPORT
                      WVALUE,     // wValue
                      WINDEX,     // wIndex (interface)
                      data,
                      WLENGTH,
                      1000        // timeout in ms
                  );

                  int level;

                  if (transferred > 0) {
                      level = data[4];
                      printf("Current level: %d\n", level);
                      level += 1;
                      if (level > 3)
                        level = 0;
                      if (level < 0)
                        level = 0;
                  } else {
                      fprintf(stderr, "Control transfer failed: %d\n", transferred);
                  }

                  if (argc >= 2) {
                    level = atoi(argv[1]);
                  }

                  data[4] = (unsigned char)level;

                  // Send the control transfer
                  transferred = libusb_control_transfer(
                      dev_handle,
                      0x21,       // bmRequestType: Host to Device | Class | Interface
                      0x09,       // bRequest: SET_REPORT
                      WVALUE,     // wValue
                      WINDEX,     // wIndex (interface)
                      data,
                      WLENGTH,
                      1000        // timeout in ms
                  );

                  if (transferred < 0) {
                      fprintf(stderr, "Control transfer failed: %d\n", transferred);
                  } else if (transferred != WLENGTH) {
                      fprintf(stderr, "Warning: Only %d bytes sent out of %d.\n", transferred, WLENGTH);
                  } else {
                      printf("Data packet sent successfully.\n");
                  }

                  // Release interface and reattach kernel driver
                  libusb_release_interface(dev_handle, WINDEX);
                  libusb_attach_kernel_driver(dev_handle, WINDEX);

                  libusb_close(dev_handle);
                  libusb_exit(ctx);

                  return 0;
              }
            '';
          in
          pkgs.stdenv.mkDerivation {
            name = "zenbook-duo-kb-bk";
            version = "0.1.0";
            src = source;
            dontUnpack = true;

            buildInputs = [
              pkgs.libusb1
              pkgs.pkg-config
            ];

            buildPhase = "cc $src -o zenbook-duo-kb-bk $(pkg-config --cflags --libs libusb-1.0)";

            installPhase = ''
              mkdir -p $out/bin
              cp zenbook-duo-kb-bk $out/bin/
            '';
          };
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/zenbook-duo-kb-bk";
        };
      });
    };
}
