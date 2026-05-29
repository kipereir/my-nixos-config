{ ... }:
{
  imports = [
    ./.
    # Any non-default programs to include
  ];

  # This code executed from within home-manager and can only affect options within its scope!
  # Any additional user-level configuration follows
  # Define options provided by programs/default.nix
  # Optionally override defaults for any program

  # It is occasionally necessary for Home Manager to change
  # configuration defaults in a way that is incompatible with
  # stateful data. This could, for example, include switching the
  # default data format or location of a file.

  # The *state version* indicates which default
  # settings are in effect and will therefore help avoid breaking
  # program configurations. Switching to a higher state version
  # typically requires performing some manual steps, such as data
  # conversion or moving files.
  home.stateVersion = "25.05";
}
