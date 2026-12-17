meta-engicam-qcom
=================

Based on Qualcomm Linux 2.1.1 (meta-qcom qli-2.1.1, Yocto wrynose)
-----------------------------------------------------------------

The Qualcomm Linux BSP is set up with [kas](https://kas.readthedocs.io), which must be installed first.

```bash
pipx install "kas>=4.8"
kas --version
```

Then download meta-qcom at the qli-2.1.1 tag and the Engicam layer:

```bash
mkdir LE.QCLINUX.2.0
cd LE.QCLINUX.2.0
git clone https://github.com/qualcomm-linux/meta-qcom.git -b qli-2.1.1
git clone https://github.com/engicam-stable/meta-engicam-qcom.git -b wrynose
```


SOMs supported
--------------

- smarcore-iq6: SoM assembled for HDMI (DSI0 to LT9611UXD)
- smarcore-iq6-lvds: SoM assembled for LVDS (DSI0 to SN65DSI84), same as smarcore-iq6 except the device tree


Boards supported
----------------

|         SOM          |                BOARD                |
|----------------------|-------------------------------------|
|     smarcore-iq6     |[smarcore_evb](docs/test_sheet_iq6_smarcore_evb.md)  |
|  smarcore-iq6-lvds   |smarcore_evb, LVDS panel Ampire AM-1280800N3TZQW-T00H on J3 pins 23-38 (LVDS1) |


Status on smarcore_evb
----------------------

Tested with `MACHINE = "smarcore-iq6"`, see the [test sheet](docs/test_sheet_iq6_smarcore_evb.md) for the commands
and the results:

- Ethernet 1 Gbps, USB 2.0 hub ports and USB 3.0 SuperSpeed (USB2), SD card SDR104, eMMC, M.2 Key B NVMe (PCIe Gen2 x1)
- HDMI (LT9611UXD) 1920x1080 with Weston, DP0, GPU Adreno 612, Venus H.264 encode/decode
- Two OV5640 cameras on CSI0 (J39) and CSI1 (J53), 1280x720 at 30 fps, GStreamer pipelines in the test sheet
- Audio SGTL5000 (QUINARY MI2S); needs JM7 on 2-3 for the 24 MHz codec clock
- EEPROM, RTC PCF85263A as `rtc0` (keeps time with the battery), UART SER2 (`/dev/ttyHS1`, J14)

Known issues:

- HDMI: the msm DRM driver cannot be bound again after an `lt9611uxd` unbind.
- LVDS: the IS31FL3293 backlight controller has no driver; the backlight is switched on or off by GPIO only.
- LVDS: the panel cable is on SN65DSI84 channel B, which has no single-link mode. The bridge runs in
  dual-link mode with pixel doubling: Weston sees 1280x800, the DPU stretches it to 2560x800 at 142.2 MHz
  on its only scaling pipe (VIG0), so the cursor and overlays are composed by the GPU.

Supported distros
-----------------

- qcom-distro: Qualcomm Linux reference distro (Wayland/Weston).

Images available
----------------

- engicam-evaluation-image

First build
-----------
- [For smarcore-iq6](#for-smarcore-iq6)

For smarcore-iq6
--------------
Set-up environment (kas fetches the other layers and creates the `build` directory):
```bash
kas shell meta-qcom/ci/iq-615-evk.yml:meta-qcom/ci/qcom-distro.yml
```

Add the Engicam meta-layer:
```bash
bitbake-layers add-layer ../meta-engicam-qcom
```

In local.conf set the machine:
```conf
MACHINE = "smarcore-iq6"
```

For the SoM assembled for LVDS use `MACHINE = "smarcore-iq6-lvds"` instead: the image and the
deploy directory are then named after `smarcore-iq6-lvds`.

Then build the image:
```bash
bitbake engicam-evaluation-image
```

Note: every `kas shell` run regenerates `build/conf/local.conf` and `build/conf/bblayers.conf`, so the layer and
the `MACHINE` set above are lost. Either repeat `bitbake-layers add-layer` and the `MACHINE` line each time you
enter `kas shell`, or, after the first `kas shell` (which fetches the layers), set up later sessions without kas,
which keeps the configuration:
```bash
cd LE.QCLINUX.2.0
source oe-core/oe-init-build-env build
```

The flashable image is generated in:
```
tmp/deploy/images/smarcore-iq6/engicam-evaluation-image-smarcore-iq6.rootfs.qcomflash/
```
For `smarcore-iq6-lvds` replace `smarcore-iq6` with `smarcore-iq6-lvds` in both names.

eMMC programming
----------------

The debug serial console is on connector J15 of the EVB (SER0, 1.8 V levels, 115200 8N1):
pin 2 SER0_RX, pin 3 SER0_TX, pin 6 GND. Pin 1 is +1.8 V: do not connect it.

### Boot mode switches

| Mode                     | SW1 | SW2 | SW3 | SW4 |
|--------------------------|-----|-----|-----|-----|
| USB programming (EDL)    | ON  | OFF | OFF | ON  |
| Normal boot from eMMC    | ON  |  -  |  -  | OFF |
| Normal boot from UFS     | OFF |  -  |  -  | OFF |

### Get QDL

Download the Qualcomm Device Loader (QDL) for Linux x64 from the
[Qualcomm Software Center](https://softwarecenter.qualcomm.com/catalog/item/Qualcomm_Device_Loader),
or directly from the command line:

```bash
wget https://softwarecenter.qualcomm.com/api/download/software/tools/Qualcomm_Device_Loader/Linux/Debian/latest.zip -O qdl.zip
unzip qdl.zip -d QDL_2.5_Linux_x64
chmod +x QDL_2.5_Linux_x64/qdl
```

QDL is also available as open source at [linux-msm/qdl](https://github.com/linux-msm/qdl).

On Linux hosts add a udev rule so a normal user can access the board in EDL mode (USB ID 05c6:9008):

```bash
echo 'SUBSYSTEMS=="usb", ATTRS{idVendor}=="05c6", ATTRS{idProduct}=="9008", MODE="0664", GROUP="plugdev"' | sudo tee /etc/udev/rules.d/51-qcom-usb.rules
sudo systemctl restart udev
```

### Flash with QDL

Set the switches for USB programming, connect the board to the host via USB and power it on.
Then, from the build directory, flash the image with the Qualcomm QDL tool:

```bash
cd tmp/deploy/images/smarcore-iq6/engicam-evaluation-image-smarcore-iq6.rootfs.qcomflash   # or the smarcore-iq6-lvds one
<path-to-qdl>/QDL_2.5_Linux_x64/qdl prog_firehose_ddr.elf rawprogram0.xml patch0.xml --storage emmc
```

When flashing is complete, power off the board, set the switches for normal boot from eMMC and power it on again.
