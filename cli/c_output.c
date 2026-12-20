
// H SECTION:
#pragma once

#include <stdint.h>
#include <stddef.h>

#define STRUCTNAME_PACKET_TAG "StructNamePacket"
typedef struct {
	uint8_t field1;
	int64_t field2;
	float field3;
	char* text;
	char* buffer;
	
} StructNamePacket;

#ifdef __cplusplus
extern "C" {
#endif

unsigned char *ser_structname_packet(const StructNamePacket *pk, size_t *out_size);
void free_structname_packet(StructNamePacket *pk);
int de_structname_packet(const unsigned char *data, size_t len, StructNamePacket *pk);

#ifdef __cplusplus
}
#endif