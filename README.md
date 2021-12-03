# ui_peripheral_agent

Temporary Notes for Dev-Ops...

## Ensure Dart code is formatted according to standards - exit if it doesn't
      - name: Format
        working-directory: ./ecp_packages/${{ matrix.plugins }}
        run: flutter format --set-exit-if-changed lib test

## Ensure Dart code contains no errors/warnings
      - name: Analyze
        working-directory: ./ecp_packages/${{ matrix.plugins }}
        run: flutter analyze lib test

## Run the tests for the main plugin and generate the coverage data
      - name: Run tests
        working-directory: ./ecp_packages/${{ matrix.plugins }}
        run: flutter test --coverage --test-randomize-ordering-seed random 

## Check the coverage data matches expectations of 100% coverage

NOTE: This needs to be disabled for the moment

      - name: Check coverage
        uses: VeryGoodOpenSource/very_good_coverage@v1.1.1
        with:
          path: ./ecp_packages/${{ matrix.plugins }}/coverage/lcov.info
          

## Building Example App

For now, we just need to ensure the APK is built correctly - doesn't need to be copied anywhere

flutter build apk --debug
