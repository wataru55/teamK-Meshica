package auth

import "testing"

func TestNewBearerToken(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name     string
		value    string
		wantZero bool
		wantErr  string
	}{
		{
			name:     "empty token",
			value:    "",
			wantZero: true,
		},
		{
			name:     "trimmed valid jwt",
			value:    "  aaa.bbb.ccc  ",
			wantZero: false,
		},
		{
			name:    "invalid format",
			value:   "not-jwt",
			wantErr: "authorization token must be a JWT",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewBearerToken(tt.value)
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

func TestBearerTokenSubject(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		token     string
		wantValue string
		wantErr   string
	}{
		{
			name:      "empty token",
			token:     "",
			wantValue: "",
		},
		{
			name:      "valid token",
			token:     "eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.eyJzdWIiOiJ1c2VyLTEifQ.",
			wantValue: "user-1",
		},
		{
			name:      "trimmed subject",
			token:     "eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.eyJzdWIiOiIgIHVzZXItMSAgIn0.",
			wantValue: "user-1",
		},
		{
			name:    "invalid payload encoding",
			token:   "aaa.***.ccc",
			wantErr: "authorization token payload is invalid",
		},
		{
			name:    "invalid payload json",
			token:   "aaa.bm90LWpzb24.ccc",
			wantErr: "authorization token payload is invalid JSON",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			token, err := NewBearerToken(tt.token)
			if err != nil {
				t.Fatalf("unexpected constructor error: %v", err)
			}

			got, err := token.Subject()
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got)
			}
		})
	}
}
