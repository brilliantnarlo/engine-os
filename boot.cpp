extern "C" {
#include <efi.h>
#include <efilib.h>
}

template <UINTN N>
static void printText(const wchar_t (&text)[N]) {
    CHAR16 buffer[N];

    for (UINTN i = 0; i < N; ++i) {
        buffer[i] = static_cast<CHAR16>(text[i]);
    }

    Print(buffer);
}

extern "C" EFI_STATUS efi_main(EFI_HANDLE image, EFI_SYSTEM_TABLE* system) {
    InitializeLib(image, system);

    printText(L"My Engine OS!\r\n");
    printText(L"Press any key to return to the firmware.\r\n");

    EFI_EVENT keyEvent = system->ConIn->WaitForKey;
    UINTN eventIndex = 0;

    return uefi_call_wrapper(
    	reinterpret_cast<void*>(system->BootServices->WaitForEvent),
    	3,
    	1,
    	&keyEvent,
    	&eventIndex
    );
}
