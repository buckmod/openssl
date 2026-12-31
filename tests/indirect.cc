#include <openssl/ssl.h>

int main() {
    SSL_CTX* context = SSL_CTX_new(TLS_client_method());
    if (!context)
        return 1;
    SSL_CTX_free(context);
    return 0;
}
