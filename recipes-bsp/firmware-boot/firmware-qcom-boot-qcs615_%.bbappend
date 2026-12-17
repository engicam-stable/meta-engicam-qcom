# Engicam SmarCore IQ6: replace the Qualcomm prebuilt devcfg_iot.mbn with
# our rebuilt one.
#
# QUPAC changes (TZ branch engicam/smarcore-iq6):
#  - QUPV3_1_SE3 (a8c000, i2c7, SMARC I2C_PM): UART_4W -> I2C/FIFO, HLOS
#  - QUPV3_1_SE2 (a88000, uart6, SMARC SER2):  SPI -> UART_4W/FIFO, HLOS
#  - QUPV3_0_SE2 and GPII4/5 owners AC_TZ -> AC_HLOS
# Without them geni fails with "Invalid proto"/"Invalid FW loaded".
#
# Source: TZ.XF.5.29.1/trustzone_images/core/settings/buses/qup_accesscontrol/
#         qupv3/config/talos/QUPAC_Access.c
# Built:  TZ.XF.5.29.1/trustzone_images/build/ms/bin/GABAANAA/devcfg_iot.mbn
# Rebuild TZ and copy the new image into files/smarcore-iq6/ after any change.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# The base recipe is allarch; the override below is machine specific, so make
# the deployed output machine specific too (avoids sstate sharing across machines).
PACKAGE_ARCH = "${MACHINE_ARCH}"

SRC_URI:append:smarcore-iq6 = " file://devcfg_iot.mbn;subdir=engicam-devcfg"

do_deploy:append:smarcore-iq6() {
    install -m 0644 ${UNPACKDIR}/engicam-devcfg/devcfg_iot.mbn \
        ${DEPLOYDIR}/${QCOM_BOOT_IMG_SUBDIR}/devcfg_iot.mbn
}
