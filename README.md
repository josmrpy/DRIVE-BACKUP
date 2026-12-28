# Mirror Backup with Robocopy

A Windows batch script that mirrors the folder it lives in to a destination you choose, with a preview before anything changes. It comes in two versions:

| Script                                       | Language | Confirm with |
| -------------------------------------------- | -------- | ------------ |
| [`DRIVE-BACKUP-EN.bat`](DRIVE-BACKUP-EN.bat) | English  | `YES`        |
| [`DRIVE-BACKUP-ES.bat`](DRIVE-BACKUP-ES.bat) | Spanish  | `SI`         |

> [!WARNING]
> This is a **mirror**. Files in the destination that don't exist in the source are **deleted**.

## Why use it

- **No installation:** copy one file into a folder or USB drive and run it.
- **Preview first:** see what will be copied and deleted.
- **Explicit confirmation:** nothing changes unless you confirm.
- **Path checks:** rejects drive roots, relative paths and nested source/destination folders.
- **Logging:** saves the result of the last run to `mirror_log.txt`.

## Getting started

### Requirements

Windows 10 or 11, which include `robocopy`, PowerShell and Notepad.

### Usage

1. Copy the script in your language into the folder or drive you want to back up.
2. Double-click it and check the detected source.
3. Enter a full destination path.
4. Review the preview. Lines marked `*EXTRA` will be deleted.
5. Close Notepad and type `YES` (English) or `SI` (Spanish) to proceed.

### Example

To back up the USB drive `H:\`, place the script at `H:\DRIVE-BACKUP-EN.bat` and enter:

```text
B:\backups\pendrive
```

Give each source its own destination folder, so one backup doesn't delete another.

## Good to know

- `System Volume Information`, `$RECYCLE.BIN`, `mirror_log.txt` and junctions are excluded.
- No version history: deletions and damaged files are replicated on the next run.
- Paths are compared as text, so the same folder reached two ways (mapped drive and `\\server\share`) isn't detected.

## Getting help

Check `mirror_log.txt` (or `%TEMP%\mirror_preview.txt` for the preview), then open an issue in this repository. See also Microsoft's [robocopy reference](https://learn.microsoft.com/windows-server/administration/windows-commands/robocopy).

## Maintainer and contributing

Maintained by **Josimar Madrigal** (josmr.py).

Contributions are welcome: open an issue first, keep CRLF line endings in the `.bat` files, apply changes to both versions, and test with disposable folders.

## License

[MIT](LICENSE)
