#ifndef EFI_BASIC_TYPES_H
#define EFI_BASIC_TYPES_H

#include "efi_types.h"

typedef unsigned long long EFI_STATUS;

typedef struct efi_h* EFI_HANDLE; // an opaque pointer

typedef struct EFI_GUID {
    UINT32 Data1;
    UINT16 Data2;
    UINT16 Data3;
    UINT8  Data4[8];
} EFI_GUID;





#endif
