obj-m += dell-smm-hwmon.o

curpwd := $(shell pwd)
kver   ?= $(shell uname -r)

KERNEL_CC := $(shell grep -qs CONFIG_CC_IS_CLANG=y /lib/modules/${kver}/build/.config && echo clang)
ifeq ($(KERNEL_CC),clang)
  LLVM_FLAGS := LLVM=1
endif

build:
	rm -rf ${curpwd}/${kver}
	mkdir -p ${curpwd}/${kver}
	cp ${curpwd}/Makefile ${curpwd}/dell-smm-hwmon.c ${curpwd}/${kver}
	make -C /lib/modules/${kver}/build M=${curpwd}/${kver} $(LLVM_FLAGS) modules

install: build
	sudo cp ${curpwd}/${kver}/dell-smm-hwmon.ko /lib/modules/${kver}/kernel/drivers/hwmon/
	sudo depmod
	sudo modprobe dell-smm-hwmon

clean:
	[ -d "${curpwd}/${kver}" ] && make -C /lib/modules/${kver}/build M=${curpwd}/${kver} $(LLVM_FLAGS) clean || true

dkms/build:
	make -C /lib/modules/${kver}/build M=${curpwd} $(LLVM_FLAGS) modules

dkms/install:
	rm -rf ${curpwd}/dkms
	mkdir -p ${curpwd}/dkms
	cp ${curpwd}/dkms.conf ${curpwd}/Makefile ${curpwd}/dell-smm-hwmon.c ${curpwd}/dkms
	sudo rm -rf /usr/src/dell-smm-hwmon-1
	sudo cp -rT dkms /usr/src/dell-smm-hwmon-1
	sudo dkms install dell-smm-hwmon/1
	sudo modprobe dell-smm-hwmon

dkms/clean:
	sudo dkms remove dell-smm-hwmon/1 --all
	make -C /lib/modules/${kver}/build M=${curpwd} $(LLVM_FLAGS) clean

.PHONY: build install clean dkms/build dkms/install dkms/clean
