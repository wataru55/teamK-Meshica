package auth

import "testing"

func TestNewAuthorizationHeader(t *testing.T) {
	t.Parallel()

	header := NewAuthorizationHeader("  Bearer aaa.bbb.ccc  ")

	bearerToken, err := header.BearerToken()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if bearerToken.IsZero() {
		t.Fatal("expected bearer token to be present")
	}
}

func TestAuthorizationHeaderBearerToken(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name     string
		value    string
		wantZero bool
		wantErr  string
	}{
		{
			name:     "empty header",
			value:    "",
			wantZero: true,
		},
		{
			name:     "valid bearer header",
			value:    "Bearer aaa.bbb.ccc",
			wantZero: false,
		},
		{
			name:    "non bearer header",
			value:   "Basic abc",
			wantErr: "authorization header must use bearer token",
		},
		{
			name:    "invalid jwt format",
			value:   "Bearer invalid-token",
			wantErr: "authorization token must be a JWT",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			header := NewAuthorizationHeader(tt.value)
			got, err := header.BearerToken()
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.IsZero() != tt.wantZero {
				t.Fatalf("expected zero=%v, got %v", tt.wantZero, got.IsZero())
			}
		})
	}
}
