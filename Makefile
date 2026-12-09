KVERSION ?= `uname -r`
KERNEL_SRC ?= /lib/modules/${KVERSION}/build
MODULEDIR ?= /lib/modules/${KVERSION}/kernel/drivers/hid

default:
	@echo -e "\n::\033[32m Compiling Fanatec kernel module\033[0m"
	@echo "========================================"
	$(MAKE) -C $(KERNEL_SRC) M="$$PWD"

clean:
	@echo -e "\n::\033[32m Cleaning Fanatec kernel module\033[0m"
	@echo "========================================"
	$(MAKE) -C $(KERNEL_SRC) M="$$PWD" clean

install:
	@echo -e "\n::\033[34m Installing Fanatec kernel module/udev rule\033[0m"
	@echo "====================================================="
	@mkdir -p ${MODULEDIR}
	@cp -v hid-fanatec.ko ${MODULEDIR}
	@rm -fv /etc/udev/rules.d/99-fanatec.rules
	@cp -v 71-fanatec.rules /etc/udev/rules.d/71-fanatec.rules
	depmod

uninstall:
	@echo -e "\n::\033[34m Uninstalling Fanatec kernel module/udev rule\033[0m"
	@echo "====================================================="
	@rm -fv ${MODULEDIR}/hid-fanatec.ko
	@rm -fv /etc/udev/rules.d/71-fanatec.rules
	@rm -fv /etc/udev/rules.d/99-fanatec.rules
	depmod
