package auth

import "testing"

func TestDeriveOIDCConfigurationURL(t *testing.T) {
	t.Parallel()

	t.Run("builds discovery url from user pool id", func(t *testing.T) {
		t.Parallel()

		discoveryURL, err := deriveOIDCConfigurationURL("ap-northeast-1_AbCdEf123")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		want := "https://cognito-idp.ap-northeast-1.amazonaws.com/ap-northeast-1_AbCdEf123/.well-known/openid-configuration"
		if discoveryURL != want {
			t.Fatalf("unexpected discovery url: %q", discoveryURL)
		}
	})

	t.Run("rejects invalid user pool id", func(t *testing.T) {
		t.Parallel()

		if _, err := deriveOIDCConfigurationURL("invalid-user-pool-id"); err == nil {
			t.Fatal("expected error for invalid user pool id")
		}
	})
}
