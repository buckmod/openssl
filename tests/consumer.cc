#include <openssl/crypto.h>
#include <openssl/ssl.h>

int main() {
    static_assert(OPENSSL_VERSION_MAJOR == 3 && OPENSSL_VERSION_MINOR == 5 &&
                  OPENSSL_VERSION_PATCH == 10);
    if (OpenSSL_version_num() != OPENSSL_VERSION_NUMBER)
        return 1;
    SSL_CTX* context = SSL_CTX_new(TLS_client_method());
    if (!context)
        return 2;
    SSL* client = SSL_new(context);
    const bool ok = client && SSL_get_SSL_CTX(client) == context;
    SSL_free(client);
    SSL_CTX_free(context);
    return ok ? 0 : 3;
}
