/*
 * Release the speaker mute on TS-x53Be.
 *
 * QNAP's x53S_pins.ko drives "Audio Mute" (north community, GPIO_14) high
 * through gpiolib, but the 6.6 kernels carry no pinctrl driver for Apollo
 * Lake, so the request fails with -EPROBE_DEFER and the amplifier stays
 * muted.  Set the output bit in the pad register instead.
 *
 * Without an argument only the state is printed; "on" releases the mute.
 */
#include <sys/mman.h>

#include <err.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define	GPO0_BASE	0xd0c50000	/* ACPI INT3452:00, see /proc/iomem */
#define	GPO0_SIZE	0x1000
#define	PADBAR		0x00c
#define	PADBAR_VALUE	0x500
#define	PAD_MUTE	14
#define	PAD_CFG0	0x44000200	/* GPIO mode, output, level 0 */
#define	PAD_CFG1	0x00001071
#define	PAD_TXSTATE	0x00000001U

int
main(int argc, char *argv[])
{
	volatile uint32_t *reg, *pad;
	uint32_t cfg0, cfg1;
	void *p;
	int fd, on;

	on = argc == 2 && strcmp(argv[1], "on") == 0;
	if (argc > 1 && !on) {
		fprintf(stderr, "usage: speaker-unmute [on]\n");
		return 2;
	}

	fd = open("/dev/mem", (on ? O_RDWR : O_RDONLY) | O_SYNC | O_CLOEXEC);
	if (fd == -1)
		err(1, "/dev/mem");
	p = mmap(NULL, GPO0_SIZE, PROT_READ | (on ? PROT_WRITE : 0),
	    MAP_SHARED, fd, GPO0_BASE);
	if (p == MAP_FAILED)
		err(1, "mmap");
	close(fd);

	reg = p;
	if (reg[PADBAR / 4] != PADBAR_VALUE)
		errx(1, "unexpected pad base 0x%x", reg[PADBAR / 4]);
	pad = reg + (PADBAR_VALUE + 8 * PAD_MUTE) / 4;
	cfg0 = pad[0];
	cfg1 = pad[1];

	/* Leave the pad alone unless it is set up the way this board does. */
	if ((cfg0 & ~PAD_TXSTATE) != PAD_CFG0 || cfg1 != PAD_CFG1)
		errx(1, "unexpected pad config 0x%08x 0x%08x", cfg0, cfg1);
	if (on && (cfg0 & PAD_TXSTATE) == 0) {
		pad[0] = cfg0 | PAD_TXSTATE;
		cfg0 = pad[0];
	}
	printf("speaker %s\n", (cfg0 & PAD_TXSTATE) ? "on" : "muted");
	return on && (cfg0 & PAD_TXSTATE) == 0;
}
