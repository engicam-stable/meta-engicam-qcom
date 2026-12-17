SUMMARY = "AudioReach topology for the Engicam SmarCore IQ6 EVB"
DESCRIPTION = "SMARCORE-IQ6 AudioReach topology: SGTL5000 on QUINARY MI2S \
(LPAIF I2S intf_idx 2 on talos), loaded by the engicam,smarcore-iq6-sndcard \
machine driver from /lib/firmware/qcom/qcs615/SMARCORE-IQ6-tplg.bin."
LICENSE = "BSD-3-Clause"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/BSD-3-Clause;md5=550794465ba0ec5312d6919e203a55f9"

# Derived from qcs615/TALOS-EVK.m4 of
# https://github.com/linux-msm/audioreach-topology.git
# (592149f12d1606ba905f4a70dfa4d436c3aac160).
# To regenerate the binary, copy SMARCORE-IQ6.m4 into an engicam/ folder of
# that repository, then:
#   m4 -I . engicam/SMARCORE-IQ6.m4 > SMARCORE-IQ6.conf
#   alsatplg -c SMARCORE-IQ6.conf -o SMARCORE-IQ6-tplg.bin
SRC_URI = " \
    file://SMARCORE-IQ6.m4 \
    file://SMARCORE-IQ6.conf \
    file://SMARCORE-IQ6-tplg.bin \
"

S = "${UNPACKDIR}"

inherit allarch

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
    install -d ${D}${nonarch_base_libdir}/firmware/qcom/qcs615
    install -m 0644 ${UNPACKDIR}/SMARCORE-IQ6-tplg.bin \
        ${D}${nonarch_base_libdir}/firmware/qcom/qcs615/
}

FILES:${PN} = "${nonarch_base_libdir}/firmware/qcom/qcs615/SMARCORE-IQ6-tplg.bin"
