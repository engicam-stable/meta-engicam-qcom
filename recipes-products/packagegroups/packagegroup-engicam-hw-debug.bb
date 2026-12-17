SUMMARY = "Engicam hardware debug tools"
DESCRIPTION = "Tools for bring-up and hardware debugging of Engicam boards: \
buses (I2C, SPI, CAN, GPIO), memory, storage, PCIe/USB, display, input, \
serial console and network PHY."

inherit packagegroup

PACKAGES = " \
    ${PN} \
    ${PN}-bus \
    ${PN}-memory \
    ${PN}-storage \
    ${PN}-peripherals \
    ${PN}-console \
    ${PN}-system \
"

RDEPENDS:${PN} = " \
    ${PN}-bus \
    ${PN}-memory \
    ${PN}-storage \
    ${PN}-peripherals \
    ${PN}-console \
    ${PN}-system \
"

# I2C / SPI / CAN / GPIO
RDEPENDS:${PN}-bus = " \
    can-utils \
    i2c-tools \
    libgpiod-tools \
    python3-smbus2 \
    spitools \
"

# Memory access and test
RDEPENDS:${PN}-memory = " \
    devmem2 \
    memtester \
"

# eMMC / UFS / NVMe / MTD / block devices
RDEPENDS:${PN}-storage = " \
    fio \
    hdparm \
    lsscsi \
    mmc-utils \
    mtd-utils \
    nvme-cli \
    ufs-utils \
"

# PCIe, display (EDID), input, sensors, Ethernet PHY
RDEPENDS:${PN}-peripherals = " \
    evtest \
    lmsensors-sensors \
    pciutils \
    phytool \
"

# Serial terminals and session multiplexers
RDEPENDS:${PN}-console = " \
    picocom \
    screen \
    tio \
    tmux \
"

# System inspection
RDEPENDS:${PN}-system = " \
    htop \
    iotop \
    lshw \
    lsof \
    sysfsutils \
"
