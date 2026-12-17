require recipes-products/images/qcom-multimedia-image.bb

SUMMARY = "Engicam evaluation image"
DESCRIPTION = "qcom-multimedia-image with additional hardware debug tools \
(I2C, SPI, CAN, GPIO, memory, storage, peripherals) for Engicam boards."

CORE_IMAGE_BASE_INSTALL += " \
    packagegroup-engicam-hw-debug \
"
