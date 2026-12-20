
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
// С SECTION:
#include "binary_formatter.h"

unsigned char *ser_structname_packet(const StructNamePacket *pk, size_t *out_size)
{
	if (out_size == NULL)
		return NULL;
	*out_size = 0;
	if (pk == NULL)
		return NULL;

	Writer w = writer_new();
	w_tag(&w, STRUCTNAME_PACKET_TAG);
	w_u8(&w, pk->field1);
	w_i64(&w, pk->field2);
	w_f32(&w, pk->field3);
	w_str(&w, pk->text);
	w_data(&w, pk->buffer);
	

	if (r.error || r.pos != r.size)
	{
		free_structname_packet(pk);
		return -1;
	}
	return 0;
}
void free_structname_packet(StructNamePacket *pk)
{
	if (pk == NULL)
		return;
	free(pk->text);
	pk->text = NULL;
	free(pk->buffer);
	pk->buffer = NULL;
}

int de_structname_packet(const unsigned char *data, size_t len, StructNamePacket *pk)
{
	if (pk == NULL)
		return -1;
	memset(pk, 0, sizeof *pk);
	if (data == NULL)
		return -1;

	Reader r = reader_new(data, len);
	r_tag(&r, GREETINGS_STRUCTNAME_TAG);
	r_u8(&r, &pk->field1);
	r_i64(&r, &pk->field2);
	r_f32(&r, &pk->field3);
	r_str(&r, &pk->text);
	r_data(&r, &pk->buffer);
	

	if (r.error || r.pos != r.size)
	{
		free_structname_packet(pk);
		return -1;
	}
	return 0;
}
