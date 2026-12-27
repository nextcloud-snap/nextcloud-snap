Describe 'https-utilities'
	Include src/https/utilities/https-utilities

	Describe 'install_custom_certificate'
		BeforeEach 'setup'
		AfterEach 'teardown'
		setup()
		{
			TEST_DIR="$(mktemp -d)"

			CUSTOM_DIRECTORY="$TEST_DIR/installed"
			CUSTOM_KEY="$CUSTOM_DIRECTORY/privkey.pem"
			CUSTOM_CERT="$CUSTOM_DIRECTORY/cert.pem"
			CUSTOM_CHAIN="$CUSTOM_DIRECTORY/chain.pem"
			CUSTOM_ENABLE_HSTS="$CUSTOM_DIRECTORY/hsts"

			mkdir "$TEST_DIR/source"
			echo "new certificate" > "$TEST_DIR/source/cert.pem"
			echo "new key" > "$TEST_DIR/source/key.pem"
			echo "new chain" > "$TEST_DIR/source/chain.pem"
		}
		teardown()
		{
			rm -rf "$TEST_DIR"
		}

		install_old_certificates()
		{
			mkdir -p "$CUSTOM_DIRECTORY"
			echo "old certificate" > "$CUSTOM_CERT"
			echo "old key" > "$CUSTOM_KEY"
			echo "old chain" > "$CUSTOM_CHAIN"
		}

		It 'copies the certificate, key and chain'
			When call install_custom_certificate \
				"$TEST_DIR/source/cert.pem" \
				"$TEST_DIR/source/key.pem" \
				"$TEST_DIR/source/chain.pem" \
				false
			The status should be success
			The contents of file "$CUSTOM_CERT" should equal "new certificate"
			The contents of file "$CUSTOM_KEY" should equal "new key"
			The contents of file "$CUSTOM_CHAIN" should equal "new chain"
			The path "$CUSTOM_ENABLE_HSTS" should not be exist
		End

		It 'enables HSTS when asked to'
			When call install_custom_certificate \
				"$TEST_DIR/source/cert.pem" \
				"$TEST_DIR/source/key.pem" \
				"$TEST_DIR/source/chain.pem" \
				true
			The status should be success
			The path "$CUSTOM_ENABLE_HSTS" should be file
		End

		Describe 'with an unreadable file'
			It 'fails if the certificate does not exist'
				When call install_custom_certificate \
					"$TEST_DIR/source/missing.pem" \
					"$TEST_DIR/source/key.pem" \
					"$TEST_DIR/source/chain.pem" \
					false
				The status should be failure
				The error should include "Unable to read '$TEST_DIR/source/missing.pem'"
				The error should include "No such file or directory"
				The path "$CUSTOM_CERT" should not be exist
			End

			It 'fails if the key does not exist'
				When call install_custom_certificate \
					"$TEST_DIR/source/cert.pem" \
					"$TEST_DIR/source/missing.pem" \
					"$TEST_DIR/source/chain.pem" \
					false
				The status should be failure
				The error should include "Unable to read '$TEST_DIR/source/missing.pem'"
				The path "$CUSTOM_KEY" should not be exist
			End

			It 'fails if the chain is not a readable file'
				When call install_custom_certificate \
					"$TEST_DIR/source/cert.pem" \
					"$TEST_DIR/source/key.pem" \
					"$TEST_DIR/source" \
					false
				The status should be failure
				The error should include "Unable to read '$TEST_DIR/source'"
				The path "$CUSTOM_CHAIN" should not be exist
			End

			It 'leaves the installed certificates alone'
				install_old_certificates

				When call install_custom_certificate \
					"$TEST_DIR/source/cert.pem" \
					"$TEST_DIR/source/missing.pem" \
					"$TEST_DIR/source/chain.pem" \
					false
				The status should be failure
				The error should include "Unable to read"
				The contents of file "$CUSTOM_CERT" should equal "old certificate"
				The contents of file "$CUSTOM_KEY" should equal "old key"
				The contents of file "$CUSTOM_CHAIN" should equal "old chain"
			End
		End
	End
End
