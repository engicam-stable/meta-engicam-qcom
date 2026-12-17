# Copyright, Linaro Ltd, 2023
# Engicam SmarCore IQ6: SGTL5000 on SMARC I2S0 = QUINARY MI2S (LPASS LPI gpio18-22)
# On talos (ADSP.VT.5.2) the LPAIF I2S devcfg only knows intf_idx 0..2; the
# quinary MI2S (the one with OSR, clocks 0x108/0x109/0x10A) is intf_idx 2,
# not I2S_INTF_TYPE_QUINARY (4), which the DSP rejects on SET_CFG.
define(`TALOS_QUI_MI2S_INTF_IDX', `2')dnl
# SPDX-License-Identifier: BSD-3-Clause
include(`audioreach/audioreach.m4')
include(`audioreach/stream-subgraph.m4')
include(`audioreach/device-subgraph.m4')
include(`util/route.m4')
include(`util/mixer.m4')
include(`audioreach/tokens.m4')
#
# Stream SubGraph  for MultiMedia Playback
#
#  ______________________________________________
# |               Sub Graph 1                    |
# | [WR_SH] -> [PCM DEC] -> [PCM CONV] -> [LOG]  |- Kcontrol
# |______________________________________________|
#
dnl Playback MultiMedia1
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-vol-playback.m4, FRONTEND_DAI_MULTIMEDIA1,
	`S16_LE', 48000, 48000, 2, 2,
	0x00004001, 0x00004001, 0x00006001, `110000')
dnl
dnl Capture MultiMedia2
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-capture.m4, FRONTEND_DAI_MULTIMEDIA2,
        `S16_LE', 48000, 48000, 1, 2,
        0x00004003, 0x00004003, 0x00006020,  `110000')
dnl
#
#
# Device SubGraph  for WSA RX0 Backend
#
#         ___________________
#        |   Sub Graph 2     |
# Mixer -| [LOG] -> [WSA EP] |
#        |___________________|
#
dnl DEVICE_SG_ADD(stream, stream-dai-id, stream-index,
dnl 	format, min-rate, max-rate, min-channels, max-channels,
dnl	interface-type, interface-index, data-format,
dnl	sg-iid-start, cont-iid-start, mod-iid-start
dnl Quinary MI2S Playback
DEVICE_SG_ADD(audioreach/subgraph-device-i2s-playback.m4, `Quinary', QUINARY_MI2S_RX,
	`S16_LE', 48000, 48000, 2, 2,
	LPAIF_INTF_TYPE_LPAIF, TALOS_QUI_MI2S_INTF_IDX, SD_LINE_IDX_I2S_SD1, DATA_FORMAT_FIXED_POINT,
	0x00004006, 0x00004006, 0x00006060, `QUINARY_MI2S_RX')
dnl
dnl Quinary MI2S Capture
DEVICE_SG_ADD(audioreach/subgraph-device-i2s-capture.m4, `Quinary', QUINARY_MI2S_TX,
        `S16_LE', 48000, 48000, 1, 2,
        LPAIF_INTF_TYPE_LPAIF, TALOS_QUI_MI2S_INTF_IDX, SD_LINE_IDX_I2S_SD0, DATA_FORMAT_FIXED_POINT,
        0x00004008, 0x00004008, 0x00006080, `QUINARY_MI2S_TX', `QUINARY_MI2S_TX')

STREAM_DEVICE_PLAYBACK_MIXER(QUINARY_MI2S_RX, ``QUINARY_MI2S_RX'', ``MultiMedia1'')
STREAM_DEVICE_PLAYBACK_ROUTE(QUINARY_MI2S_RX, ``QUINARY_MI2S_RX Audio Mixer'', ``MultiMedia1, stream0.logger1'')

dnl STREAM_DEVICE_CAPTURE_MIXER(stream-index, kcontro1, kcontrol2... kcontrolN)
STREAM_DEVICE_CAPTURE_MIXER(FRONTEND_DAI_MULTIMEDIA2, ``QUINARY_MI2S_TX'')
dnl STREAM_DEVICE_CAPTURE_ROUTE(stream-index, mixer-name, route1, route2.. routeN)
STREAM_DEVICE_CAPTURE_ROUTE(FRONTEND_DAI_MULTIMEDIA2, ``MultiMedia2 Mixer'', ``QUINARY_MI2S_TX, device128.logger1'')
