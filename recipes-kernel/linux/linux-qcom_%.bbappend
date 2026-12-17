FILESEXTRAPATHS:prepend := "${THISDIR}/linux-qcom:"

# Kernel config fragments for Engicam SmarCore IQ6
SRC_URI:append:smarcore-iq6 = " \
    file://configs/lt9611uxd.cfg \
    file://configs/sn65dsi84.cfg \
"

# Engicam SmarCore IQ6 kernel patches, exported with git format-patch from
# the devtool workspace (devtool-patched..HEAD). Keep them in order.
SRC_URI:append:smarcore-iq6 = " \
    file://smarcore-iq6/0001-added-lt9611uxd-driver.patch \
    file://smarcore-iq6/0002-iq6-first-commit.patch \
    file://smarcore-iq6/0003-arm64-dts-qcom-add-Engicam-SmarCore-IQ6-starter-kit.patch \
    file://smarcore-iq6/0004-arm64-dts-qcom-smarcore-iq6-starterkit-add-OV5640-ca.patch \
    file://smarcore-iq6/0005-pinctrl-qcom-qcs615-lpass-lpi-add-quinary-MI2S-funct.patch \
    file://smarcore-iq6/0006-ASoC-qcom-sc8280xp-add-Engicam-SmarCore-IQ6-sound-ca.patch \
    file://smarcore-iq6/0007-arm64-dts-qcom-smarcore-iq6-starterkit-add-SGTL5000-.patch \
    file://smarcore-iq6/0008-arm64-dts-qcom-smarcore-iq6-starterkit-make-the-PCF8.patch \
    file://smarcore-iq6/0009-drm-bridge-lt9611uxd-fix-hang-on-driver-unbind.patch \
    file://smarcore-iq6/0010-arm64-dts-qcom-add-Engicam-SmarCore-IQ6-starter-kit-.patch \
    file://smarcore-iq6/0011-drm-msm-dpu-stretch-planes-when-the-bridge-doubles-t.patch \
    file://smarcore-iq6/0012-drm-bridge-ti-sn65dsi83-add-dual-link-pixel-doubling.patch \
    file://smarcore-iq6/0013-arm64-dts-qcom-smarcore-iq6-starterkit-lvds-drive-th.patch \
"
