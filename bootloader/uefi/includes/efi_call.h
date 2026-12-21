#if defined(__GNUC__) && defined (__x86_64__)
    #define EFIAPI __attribute__((ms_abi))
#else
    #define EFIAPI
#endif
