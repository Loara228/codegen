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
	w_u16(&w, pk->field);
	w_u32(&w, pk->title);
	w_u64(&w, pk->buffuer);
	

	if (r.error || r.pos != r.size)
	{
		free_structname_packet(pk);
		return -1;
	}
	return 0;
}