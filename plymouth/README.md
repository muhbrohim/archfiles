# Plymouth boot splash

Plymouth is installed by `install.sh` but enabling the splash requires
manual steps because it touches the kernel cmdline and initramfs.

## 1. Pick a theme

List installed themes:

```bash
plymouth-set-default-theme -l
```

Choose one (e.g. `bgrt`) and apply it:

```bash
sudo plymouth-set-default-theme -R bgrt
```

The `-R` flag regenerates the initramfs via `mkinitcpio -P`.

## 2. Kernel parameters

Edit your bootloader config and add to the kernel cmdline:

```
quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0
```

- systemd-boot: `/boot/loader/entries/*.conf`, `options` line.
- GRUB: `/etc/default/grub`, `GRUB_CMDLINE_LINUX_DEFAULT`, then
  `sudo grub-mkconfig -o /boot/grub/grub.cfg`.

## 3. mkinitcpio hooks

Ensure `plymouth` is in `HOOKS=` in `/etc/mkinitcpio.conf` **after**
`udev` and before `encrypt`/`lvm2` if you use them. Then:

```bash
sudo mkinitcpio -P
```

## 4. Reboot

You should see the splash before greetd takes over.
