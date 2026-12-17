---
board: smarcore_evb
module: iq6_smarcore
---



# Test sheet SmarCore IQ6 Evaluation Board

![SmarCore EVB](images/smarc_evb.png)

## Test sheet

## Version: 0.1

## Preliminary

Build `engicam-evaluation-image` with `MACHINE=smarcore-iq6` (layer `meta-engicam-qcom`) and flash it to the eMMC with QDL.
The device tree is loaded by UEFI from the `dtb_a`/`dtb_b` VFAT partitions (`combined-dtb.dtb`), the kernel is the UKI
`/boot/EFI/Linux/linux-smarcore-iq6.efi`. Linux runs at EL2 with KVM.

Status legend: **OK** = passed, **KO** = failed / open issue, **N/A** = not applicable to this SOM/EVB,
**NT** = not tested yet.

---

## Board Type: SmarCore Evaluation Board

## SOM Type: SmarCore IQ6 (Qualcomm QCS615)

---

## Boot tests

| Test | Status |
|---|---|
| [Boot from eMMC](#boot-from-emmc) | OK |
| [Firmware devcfg (QUPAC)](#firmware-devcfg-qupac) | OK |

## Test Notes:

### Boot from eMMC

Power on the board with the image flashed on eMMC. The system reaches the login prompt on the debug console and Weston
starts on HDMI.

The default account for login is:

```
user: root
pass: oelinux123
```

### Firmware devcfg (QUPAC)

`devcfg_iot.mbn` is rebuilt from the TZ branch `engicam/smarcore-iq6` and shipped by
`recipes-bsp/firmware-boot/firmware-qcom-boot-qcs615_%.bbappend`. It configures QUPV3_1_SE3 as I2C (SMARC I2C_PM) and
QUPV3_1_SE2 as UART (SMARC SER2). With the Qualcomm default devcfg those SEs fail with `Invalid FW loaded` /
`Invalid proto`.

```
root@smarcore-iq6:~# dmesg | grep -iE "invalid (fw|proto)"
root@smarcore-iq6:~#
```

---

## Kernel Linux tests

| Status | Test | Note |
|:---:|---|---|
| OK | Ethernet (GBE0) | link 1 Gbps, [note1](#note-1) |
| OK | USB1 (hub, USB 2.0) | tested with USB stick, [note2](#note-2) |
| OK | USB2 (USB 3.0 SuperSpeed) | tested with USB stick, [note2](#note-2) |
| OK | USB3 (hub, USB 2.0) | tested with USB stick, [note2](#note-2) |
| OK | SD card | SDR104, [note3](#note-3) |
| OK | eMMC | boot system from eMMC |
| OK | EEPROM (i2c5 @0x50) | [note4](#note-4) |
| OK | UART SER2 ttyHS1 (J14) | port opens, [note5](#note-5) |
| OK | UART SER2 loopback (J14) | tested by user, [note5](#note-5) |
| OK | Linux Console | |
| OK | RTC PCF85263A (rtc0) | keeps time with the board off (battery), [note6](#note-6) |
| OK | Reboot | |
| OK | HDMI (LT9611UXD) | 1920x1080@60, Weston, [note7](#note-7) |
| OK | DP0 (J2) | tested by user with DP monitor on both SOMs |
| OK | LVDS (SN65DSI84, J3) | LVDS SOM variant, `MACHINE=smarcore-iq6-lvds`, 1280x800 Weston, [note13](#note-13) |
| OK | LVDS backlight | on/off by GPIO only: IS31FL3293 (i2c3 @0x6c) has no driver, [note13](#note-13) |
| OK | GPU Adreno 612 | glmark2 1321, [note8](#note-8) |
| OK | Video codec (Venus) | H.264 encode/decode, [note9](#note-9) |
| OK | ADSP / CDSP remoteproc | running |
| OK | Audio (SGTL5000) | playback 48 kHz, [note10](#note-10) |
| OK | M.2 Key B PCIe | NVMe Gen2 x1, [note11](#note-11) |
| OK | MIPI-CSI (Camera CSI0, J39) | OV5640 1280x720@30, [note12](#note-12) |
| OK | MIPI-CSI (Camera CSI1, J53) | OV5640 1280x720@30, [note12](#note-12) |

---

## Note

### Note 1

Ethernet link check and throughput with `iperf3` (server on the board, client on a host of the same LAN).

```
root@smarcore-iq6:~# ethtool eth0 | grep -E "Speed|Link detected"
	Speed: 1000Mb/s
	Link detected: yes
root@smarcore-iq6:~# iperf3 -s -1
host:~$ iperf3 -c <board-ip> -t 10        # board receives: 937 Mbit/s
root@smarcore-iq6:~# iperf3 -s -1
host:~$ iperf3 -c <board-ip> -t 10 -R     # board sends: 941 Mbit/s
```

### Note 2

USB stick in each EVB connector, read-only test.

```
root@smarcore-iq6:~# lsusb -t
root@smarcore-iq6:~# dd if=/dev/sda of=/dev/null bs=1M count=256 iflag=direct
```

| Connector | Bus / port | Speed | Read |
|---|---|---|---|
| USB1 | 1-1.2 (USB2514 hub, `a800000`) | 480 Mbps | 19.5 MB/s |
| USB2 | 3-1 (`a600000`, SuperSpeed) | 5 Gbps | 96.3 MB/s |
| USB3 | 1-1.3 (USB2514 hub, `a800000`) | 480 Mbps | 19.8 MB/s |

The SoC has a single SuperSpeed port and it goes to the connector labelled USB2. The low throughput on the hub ports
and the USB1 disconnections seen with the first stick did not show up in the retest by the user on the second SOM with
another stick.

### Note 3

Insert a microSD card. Card detect is GPIO99, card power is GPIO40 (`SDIO_PWR_EN`).

```
root@smarcore-iq6:~# dmesg | grep mmc1
mmc1: new UHS-I speed SDR104 SDHC card at address ...
root@smarcore-iq6:~# dd if=/dev/mmcblk1 of=/dev/null bs=1M count=256 iflag=direct
268435456 bytes (268 MB, 256 MiB) copied, ..., 71.5 MB/s
```

Use a good quality card: a card that stays in high speed at 3.3 V (no UHS, `timing spec: 2` in
`/sys/kernel/debug/mmc1/ios`) gave read I/O errors and below 2 MB/s, while a UHS-I card on the same board runs
SDR104 at 202 MHz.

### Note 4

Write, read back and restore a free page. Write protect (GPIO84) is handled by the at24 driver.
Do not write to 0x58/0x59: it is the EEPROM identification page and it can be locked permanently.

```
root@smarcore-iq6:~# E=/sys/bus/i2c/devices/2-0050/eeprom
root@smarcore-iq6:~# dd if=/dev/urandom of=/tmp/p bs=256 count=1
root@smarcore-iq6:~# dd if=/tmp/p of=$E bs=256 seek=511 count=1
root@smarcore-iq6:~# dd if=$E bs=256 skip=511 count=1 | cmp - /tmp/p && echo OK
```

### Note 5

SER2 is `/dev/ttyHS1` on J14. For the loopback fit jumpers on J14 pin 2-3 (RX-TX) and pin 4-5 (CTS-RTS); do not
touch pin 1 (+1.8 V) and pin 6 (GND).

```
root@smarcore-iq6:~# stty -F /dev/ttyHS1 115200 raw -echo
root@smarcore-iq6:~# cat /dev/ttyHS1 &
root@smarcore-iq6:~# echo "engicam" > /dev/ttyHS1
```

### Note 6

The SOM RTC is `rtc0` (PCF85263A, i2c3 @0x51); `rtc1` is the PMIC RTC. Both are fixed by DT aliases, so the kernel
sets the system clock from the PCF85263A at boot and writes the NTP time back to it.

```
root@smarcore-iq6:~# hwclock -w -f /dev/rtc0
root@smarcore-iq6:~# hwclock -r -f /dev/rtc0
```

Retention with the board off needs a battery in U16/J45 (path DS4 -> SMARC VDD_RTC -> SOM +VCOIN): with the battery
fitted the time is kept with the board off (tested by user). Without it the chip restarts from 2000-01-01 with the OS
flag set.

```
root@smarcore-iq6:~# dmesg | grep -E "pcf85363|rtc-pm8xxx"
rtc-pm8xxx c440000.spmi:pmic@0:rtc@6000: registered as rtc1
pcf85363 1-0051: registered as rtc0
pcf85363 1-0051: setting system clock to ...
```

### Note 7

```
root@smarcore-iq6:~# dmesg | grep -i lt9611
lt9611uxd 1-0041: current version: 0x0101
lt9611uxd 1-0041: HDMI connected
root@smarcore-iq6:~# systemctl is-active weston
active
```

The LT9611UXD is on i2c3 (`88c000`). Unbinding the `lt9611uxd` driver or removing the module returns cleanly, but
it tears down the whole msm DRM device, GPU included, and binding again fails in the Adreno GPU
(`failed to bind 5000000.gpu ... -28`, OPP table already set up by the first bind). To get HDMI back, reboot.

### Note 8

```
root@smarcore-iq6:~# glmark2-es2-wayland -s 800x600
...
glmark2 Score: 1321
```

Renderer FD612 (Mesa freedreno), OpenGL ES 3.2.

### Note 9

Round trip of 60 frames 640x480: encode to H.264, decode, PSNR(Y) 63-66 dB. The Venus node numbers depend on how
many camera nodes CAMSS creates: with both CSI cameras enabled they are `/dev/video10` and `/dev/video11`, in either
order (it changes between boots), so check them with `v4l2-ctl --list-devices`. GStreamer finds them by itself
through `v4l2h264enc` and `v4l2h264dec`.

```
root@smarcore-iq6:~# v4l2-ctl --list-devices
```

### Note 10

The SGTL5000 (i2c5 @0x0a, rev 0x11) needs JM7 on 2-3 (24 MHz oscillator OSC1 as SYS_MCLK). The `SMARCORE-IQ6` sound
card (QUINARY MI2S, codec clock provider, LPASS MI2S consumer) and its AudioReach topology are created, and the DSP
accepts the graph. Enable the route first; `hw:0,0` only takes 48 kHz, so use `plughw` for other files:

```
root@smarcore-iq6:~# amixer -c0 cset name="QUINARY_MI2S_RX Audio Mixer MultiMedia1" 1
root@smarcore-iq6:~# aplay -D plughw:0,0 /root/sample1.wav
```

Playback runs: `hw_ptr` advances at 48 kHz and `aplay` ends without errors. The codec is the bit clock and frame
clock master (`CHIP_I2S_CTRL` 0x01b0).

```
root@smarcore-iq6:~# aplay -D plughw:0,0 -f S16_LE -r 48000 -c 2 -d 4 /dev/urandom
root@smarcore-iq6:~# grep hw_ptr /proc/asound/card0/pcm0p/sub0/status
```

Bit clock path (SOM and EVB schematics):

```
SGTL5000 pin 24 I2S_SCLK - PCBTB28 - SMARC S42 I2S0_CK - SOM R288 (0R) - QCS615 ball AT18 = SSC18 (LPI gpio18)
```

Faulty SOM sample: on the first SOM tested, playback stalled (stream RUNNING, `hw_ptr` stuck at 0, `aplay` ended with
`write error: Input/output error`). The bit clock never reached the SoC: with SSC18 set as a plain GPIO output driven
low and the codec in slave mode, PCBTB28 stayed at 1.8 V and the SSC18 pad read 1 in 100/100 samples, while SSC20,
SSC21 and SSC22 followed the output. The same SOM also had the CCI1 SCL pad stuck high ([note12](#note-12)). A second
SOM on the same EVB plays with the same software, so the fault belongs to that SOM (suspected BGA solder bridge or
damaged pad). Pending board-off checks on that SOM: resistance from SMARC S42 and S1 to GND, +1V8 and +3V3, R288,
X-ray of the AT18 ball.

Note: the R312 near the codec is on the EVB, the 10k pull-down on SYS_MCLK (PCBTB29); the SOM R312 is a not fitted
option from SMARC S43 to SSC19 and is not in the audio path.

### Note 11

```
root@smarcore-iq6:~# dmesg | grep -i "link up"
... PCIe Gen.2 x1 link up
root@smarcore-iq6:~# dd if=/dev/nvme0n1 of=/dev/null bs=1M count=1024 iflag=direct
1073741824 bytes (1.1 GB, 1.0 GiB) copied, ..., 269 MB/s
```

Tested with an Innodisk 3TE6 64 GB NVMe. The SoC has a single Gen2 lane (PCIE_A).

### Note 12

OV5640 on CSI0 (J39) and CSI1 (J53), CCI bus 400 kHz, `rotation = <180>` in the DT. The CSI1 camera is built when
`SMARCORE_CSI1_CAM` is 1 in `smarcore-iq6-starterkit.dts` (default).

| Camera | Sensor | Pipeline | Video node |
|---|---|---|---|
| CSI0 (J39) | `ov5640 4-003c` | csiphy0 -> csid0 -> vfe0_rdi0 | `/dev/video0` |
| CSI1 (J53) | `ov5640 5-003c` | csiphy1 -> csid1 -> vfe1_rdi0 | `/dev/video3` |

`media-ctl` applies only the last `-l` and the last `-V` given on one command line: use one call per link and per
format, otherwise `VIDIOC_STREAMON` fails with `Broken pipe`. Example for CSI1:

```
root@smarcore-iq6:~# media-ctl -d /dev/media0 -r
root@smarcore-iq6:~# media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid1":0[1]'
root@smarcore-iq6:~# media-ctl -d /dev/media0 -l '"msm_csid1":1->"msm_vfe1_rdi0":0[1]'
root@smarcore-iq6:~# media-ctl -d /dev/media0 -V '"ov5640 5-003c":0[fmt:UYVY8_1X16/1280x720]'
root@smarcore-iq6:~# media-ctl -d /dev/media0 -V '"msm_csiphy1":0[fmt:UYVY8_1X16/1280x720]'
root@smarcore-iq6:~# media-ctl -d /dev/media0 -V '"msm_csid1":0[fmt:UYVY8_1X16/1280x720]'
root@smarcore-iq6:~# media-ctl -d /dev/media0 -V '"msm_vfe1_rdi0":0[fmt:UYVY8_1X16/1280x720]'
root@smarcore-iq6:~# v4l2-ctl -d $(media-ctl -d /dev/media0 -e msm_vfe1_video0) \
    --set-fmt-video=width=1280,height=720,pixelformat=UYVY --stream-mmap --stream-count=60 --stream-to=/tmp/cam1.uyvy
```

For CSI0 use `ov5640 4-003c`, `msm_csiphy0`, `msm_csid0`, `msm_vfe0_rdi0` and `msm_vfe0_video0`.

Result: 60 frames at 30.27 fps on CSI1 and 30.30 fps on CSI0, no errors.

#### GStreamer

GStreamer does not configure the media graph: set the links and formats first, for both cameras at once, with this
script (save it as `/root/camsetup.sh`, run it again after every boot):

```
#!/bin/sh
# Configure the CAMSS media graph for both OV5640 (1280x720 UYVY)
M="media-ctl -d /dev/media0"; F="UYVY8_1X16/1280x720"
$M -r
setup() { cam=$1 phy=$2 csid=$3 vfe=$4
 $M -l "\"msm_csiphy$phy\":1->\"msm_csid$csid\":0[1]"; $M -l "\"msm_csid$csid\":1->\"msm_vfe${vfe}_rdi0\":0[1]"
 $M -V "\"ov5640 $cam\":0[fmt:$F]"; $M -V "\"msm_csiphy$phy\":0[fmt:$F]"
 $M -V "\"msm_csid$csid\":0[fmt:$F]"; $M -V "\"msm_vfe${vfe}_rdi0\":0[fmt:$F]"
}
setup 4-003c 0 0 0
setup 5-003c 1 1 1
```

Then CSI0 is `/dev/video0` and CSI1 is `/dev/video3`. The caps must match the format set with `media-ctl`
(UYVY 1280x720), otherwise `v4l2src` fails with `Failed to allocate required memory`. The OV5640 driver applies the
`rotation = <180>` of the DT, so the frames are already upright.

```
root@smarcore-iq6:~# sh /root/camsetup.sh
```

Live view on Weston (HDMI); use `/dev/video0` for CSI0:

```
root@smarcore-iq6:~# export XDG_RUNTIME_DIR=/run WAYLAND_DISPLAY=wayland-0
root@smarcore-iq6:~# gst-launch-1.0 v4l2src device=/dev/video3 ! video/x-raw,format=UYVY,width=1280,height=720 ! videoconvert ! waylandsink sync=false
```

Frame rate without display:

```
root@smarcore-iq6:~# gst-launch-1.0 -v v4l2src device=/dev/video3 num-buffers=150 ! video/x-raw,format=UYVY,width=1280,height=720 ! \
    fpsdisplaysink video-sink=fakesink text-overlay=false sync=false | grep -o "rendered: .*" | tail -1
rendered: 145, dropped: 0, current: 30.27, average: 30.48
```

Both cameras at the same time:

```
root@smarcore-iq6:~# gst-launch-1.0 v4l2src device=/dev/video0 ! video/x-raw,format=UYVY,width=1280,height=720 ! videoconvert ! waylandsink sync=false \
    v4l2src device=/dev/video3 ! video/x-raw,format=UYVY,width=1280,height=720 ! videoconvert ! waylandsink sync=false
```

JPEG snapshots and H.264 recording with the Venus encoder (150 frames, 5 s):

```
root@smarcore-iq6:~# gst-launch-1.0 v4l2src device=/dev/video0 num-buffers=10 ! video/x-raw,format=UYVY,width=1280,height=720 ! videoconvert ! jpegenc ! \
    multifilesink location=/tmp/cam0_%02d.jpg
root@smarcore-iq6:~# gst-launch-1.0 -e v4l2src device=/dev/video3 num-buffers=150 ! video/x-raw,format=UYVY,width=1280,height=720 ! videoconvert ! \
    video/x-raw,format=NV12 ! v4l2h264enc ! h264parse ! mp4mux ! filesink location=/tmp/cam1.mp4
root@smarcore-iq6:~# gst-launch-1.0 filesrc location=/tmp/cam1.mp4 ! qtdemux ! h264parse ! v4l2h264dec ! \
    videoconvert ! waylandsink
```

With no HDMI monitor connected at boot `weston.service` failed: connect the monitor
and run `systemctl restart weston`.

Seen once, not reproduced (old kernel of 2026-09-25): after a series of failed pipelines every `STREAMON` failed
with `Failed to allocate required memory` and `dmesg` showed a `WARNING ... call_s_stream` from `qcom_camss`
(a subdev left in the streaming state). A reboot clears it.

Path (SOM and EVB schematics), the same as CSI0:

| Signal | SoC | SOM | SMARC | EVB | J53 |
|---|---|---|---|---|---|
| SCL (I2C_CAM1_CK) | GPIO35 | R303 2K2 pull-up | S1 | Q27-A BSD235N, R205 3K3 pull-up | pin 3 |
| SDA (I2C_CAM1_DAT) | GPIO34 | R304 2K2 pull-up | S2 | Q27-B BSD235N, R209 3K3 pull-up | pin 5 |
| CAM1_PWR# | GPIO29 | | P109 | Q26-B | pin 49 |
| CAM1_RST# | GPIO75 | | P111 | Q26-A | pin 50 |

Faulty SOM sample: on the first SOM tested every transfer on CCI master 1 timed out (`cci master 1 queue 0 timeout`),
because the GPIO35 pad could not be driven low. Pad readback with the CCI driver unbound (GPIO output, toggled 100
times, level read from the pad):

| Pad | Net | First SOM: driven 0, read 0 | Second SOM: driven 0, read 0 |
|---|---|---|---|
| GPIO32 | CCI0_SDA (S7) | 100/100 | 100/100 |
| GPIO33 | CCI0_SCL (S5) | 100/100 | 100/100 |
| GPIO34 | CCI1_SDA (S2) | 100/100 | 100/100 |
| GPIO35 | CCI1_SCL (S1) | 0/100 | 100/100 |

Driven 1 reads 1 in 100/100 on every pad of both SOMs. See [note10](#note-10) for the other pad stuck on the first SOM.

### Note 13

LVDS SOM variant (SN65DSI84 U6 fitted instead of the LT9611UXD U5), image built with `MACHINE=smarcore-iq6-lvds`
(device tree `smarcore-iq6-starterkit-lvds`). Panel: Ampire AM-1280800N3TZQW-T00H 1280x800, cable on J3 pins 23-38
(SMARC LVDS1).

LVDS1 is SN65DSI84 channel B, and the bridge has no single-link mode on channel B: in single-link mode (channel A)
the panel stays black, even with the bridge test pattern. The bridge therefore runs in dual-link mode with pixel
doubling (`engicam,lvds-pixel-double`): Weston sees 1280x800 at 71.1 MHz, the DPU stretches it to 2560x800 at
142.2 MHz on the VIG0 pipe and each LVDS channel carries the whole image.

```
root@smarcore-iq6-lvds:~# systemctl is-active weston
active
root@smarcore-iq6-lvds:~# grep -E "mode:|sspp\[|src\[|dst\[" /sys/kernel/debug/dri/0/state | head -4
	sspp[0]=sspp_0
	src[0]=1280x800+0+0
	dst[0]=2560x800+0+0
	mode: "1280x800": 58 71100 1280 1320 1400 1440 800 835 837 845 0x48 0x0
```

Load test, with a GL client on Weston: vblank counter (IRQ 27) and underrun counter (IRQ 26) over 10 s:

```
root@smarcore-iq6-lvds:~# su weston -s /bin/sh -c "XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-1 \
    timeout 20 glmark2-es2-wayland --benchmark build --run-forever" &
root@smarcore-iq6-lvds:~# grep -E "IRQ=\[0, 2[67]\]" /sys/kernel/debug/dri/0/debug/core_irq
IRQ=[0, 26] count:0 ...
IRQ=[0, 27] count:422 ...
root@smarcore-iq6-lvds:~# sleep 10; grep -E "IRQ=\[0, 2[67]\]" /sys/kernel/debug/dri/0/debug/core_irq
IRQ=[0, 26] count:0 ...
IRQ=[0, 27] count:1006 ...
```

Result: Weston desktop shown correctly on the panel, 58 Hz, no underruns, no DPU, DSI or bridge errors in `dmesg`.

Notes:

- The bridge answers at i2c3 0x2d (ADDR pulled up on the SOM); its IRQ (GPIO60) is not used, the driver polls the
  error status. `sn65dsi83 1-002d: supply vcc not found, using dummy regulator` is expected.
- sm6150 has a single scaling pipe (VIG0), used by the Weston primary plane: the cursor and overlays are composed
  by the GPU.
- Backlight: LCD0_BKLT_EN on GPIO53 (`gpio-backlight`), LCD0_BKLT_PWM (GPIO59) held high, panel power LCD0_VDD_EN
  on GPIO77. No brightness control (IS31FL3293 has no driver).

---

## Known issues

| Issue | Where |
|---|---|
| HDMI: msm DRM cannot be bound again after a `lt9611uxd` unbind (Adreno OPP) | msm kernel driver, see [note7](#note-7) |
