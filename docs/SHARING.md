# UniShelf sharing

UniShelf receives Android `ACTION_SEND` and `ACTION_SEND_MULTIPLE` shares in an internal Share to UniShelf screen. A batch can be saved to `Received`, a semester folder, or a folder selected through Storage Access Framework. Private destinations use temporary `.part` files, flush them, and atomically rename completed copies; failed copies are removed. A shared file can remain in Received until the user chooses a destination later.

The receiver uses content URIs and never asks the sender for a network address. A scanner or another app can send one or many images/PDFs directly to UniShelf through the device share sheet. Nearby transport and QR pairing are separate features and are not claimed until a real transport implementation is tested.
