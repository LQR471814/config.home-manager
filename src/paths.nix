{ USER, HOME }:
{
  virt_shared = "/srv/shared";
  usb = "/run/media/${USER}";
  home = {
    school = "${HOME}/Documents/Projects/School";
    recruiting = "${HOME}/Documents/Projects/Recruiting";
    music = "${HOME}/Music";
    downloads = "${HOME}/Downloads";
    documents = "${HOME}/Documents";
    code = "${HOME}/Code";
    notes = "${HOME}/Notes";
    applications = "${HOME}/Applications";
    trash = "${HOME}/.local/share/Trash";
  };
}
