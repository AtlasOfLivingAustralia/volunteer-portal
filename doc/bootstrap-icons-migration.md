# Bootstrap Icons migration

The application vendors Bootstrap Icons 1.13.2 in
`grails-app/assets/lib/compile/bootstrap-icons-1.13.2/`. Its stylesheet is
included in `digivol.css`; the asset pipeline fingerprints both font formats.
The vendor directory includes the upstream MIT license.

The following Font Awesome 4 icons do not have exact Bootstrap Icons
counterparts and were replaced with the closest available symbols. These
choices should be reviewed in the relevant screens.

| Former icon | Replacement | Difference |
| --- | --- | --- |
| `fa-address-book` | `bi-person-lines-fill` | Person and lines rather than an address book. |
| `fa-angle-right` | `bi-chevron-right` | A wider chevron. |
| `fa-arrows`, `fa-compress`, `fa-expand` | `bi-arrows-move`, `bi-arrows-collapse`, `bi-arrows-expand` | Arrow shapes and directions differ. |
| `fa-clone` | `bi-copy` | Copy symbol rather than overlapping windows. |
| `fa-external-link`, `fa-external-link-alt`, `fa-share-square-o` | `bi-box-arrow-up-right` | The box and arrow differ. |
| `fa-hourglass-half` | `bi-hourglass-split` | Hourglass sand is depicted differently. |
| `fa-id-card-o` | `bi-person-vcard` | V-card rather than the original ID card. |
| `fa-indent` | `bi-text-indent-left` | Indentation symbol differs. |
| `fa-list-alt`, `fa-th-list` | `bi-card-list`, `bi-list-ul` | List/card layout differs. |
| `fa-long-arrow-left` | `bi-arrow-left` | Normal-length arrow. |
| `fa-quote-right` | `bi-quote` | Quote marks rather than a right quote. |
| `fa-signal` | `bi-reception-4` | Reception bars have a different shape. |
| `fa-spinner` | `bi-arrow-repeat` | Rotating arrows instead of a segmented spinner. |
| `fa-window-maximize`, `fa-window-minimize` | `bi-window`, `bi-dash-lg` | Window outline and dash replace the original controls. |

`fa-sm` and `fa-external-link-alt` were already used in application markup
despite not being Font Awesome 4 classes; they now have working equivalents.
