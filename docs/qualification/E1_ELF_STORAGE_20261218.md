# ELF storage on the E1 camera host

2026-12-18 · Noetix E1 · read-only observation

## ELF storage

The eMMC reports 28.9 GiB. The factory layout places the root filesystem
on the 14 GiB sixth partition and mounts the 14.5 GiB eighth partition at
`/userdata` via fstab. Both use ext4. Root had 59 MiB available to the
login user despite 7.2 GiB free on the data partition. The camera needs no
local recording or repartitioning.

The inactive Miniconda installation and pip download cache were copied
together with permissions, hard links and extended attributes to the private
`/userdata/elf` directory. An rsync checksum comparison preceded the switch.
The home paths `~/miniconda3` and `~/.cache/pip` remain valid via symlinks.
The previously displaced cache entry was returned from tmpfs. The conda
base interpreter and the lerobot interpreter were checked through the
original paths. If a future boot loses these paths, check the `/userdata`
mount before reinstalling anything.

A headless x11vnc loop logged display-open failures every two seconds.
The previous syslog alone was 621 MiB uncompressed. The local logrotate
policy now compresses syslog on rotation and checks a 96 MiB size trigger
at each scheduled run. It retains up to 28 archives. Other logs retain
their original rules. The original policy is on the board under
`/userdata/logrotate-backup-20261218/rsyslog`. The VNC service, its access
configuration, the vendor kernel tree and the robot services were left alone.

After the move and the checked rotation, root had **5.2 GiB free** (61%
used), and the data partition had **2.9 GiB free** (79% used). The archive
compressed from 621 MiB to 27 MiB, with a byte-for-byte comparison against
the original. The active log rotated successfully. The Python versions
were 3.13.5 in base and 3.10.18 in lerobot. Check the same paths with
`df -h / /userdata`, `~/miniconda3/bin/conda info --envs` and
`~/miniconda3/bin/conda run -n lerobot python -B --version`.
