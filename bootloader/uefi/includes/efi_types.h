#ifndef EFI_TYPES_H
#define EFI_TYPES_H

// unsigned integers
typedef unsigned char UINT8;
typedef unsigned short int UINT16;
typedef unsigned int UINT32;
typedef unsigned long long UINT64;

// signed integers
typedef signed char INT8;
typedef short int INT16;
typedef int INT32;
typedef long long INT64;

// native width typdefs for 32-bits system it is 32-bit and for 64bits system it is 64-bits
typedef unsigned long long UINTN;
typedef long long INTN;

#endif
