#!/usr/bin/env node
/**
 * Linux-runnable mirror of AppUpdateTrust URL allowlist rules.
 * Keep in sync with OpenCleanMyMac/Sources/AppUpdateTrust/AppUpdateTrust.swift
 */

const ALLOWED_REDIRECT_HOSTS = new Set([
  'github.com',
  'objects.githubusercontent.com',
  'release-assets.githubusercontent.com',
])

function isAllowedZipURL(urlString) {
  let url
  try {
    url = new URL(urlString)
  } catch {
    return false
  }
  if (url.protocol !== 'https:') return false
  if (url.hostname.toLowerCase() !== 'github.com') return false
  const parts = url.pathname.split('/').filter(Boolean)
  if (parts.length < 5) return false
  return (
    parts[0].toLowerCase() === 'mponzo' &&
    parts[1].toLowerCase() === 'maccleaner' &&
    parts[2] === 'releases' &&
    parts[3] === 'download' &&
    parts[4].length > 0
  )
}

function isAllowedDownloadHost(host) {
  if (!host) return false
  return ALLOWED_REDIRECT_HOSTS.has(String(host).toLowerCase())
}

function normalizeSHA256Hex(raw) {
  const hex = String(raw).trim().toLowerCase()
  if (hex.length !== 64 || !/^[0-9a-f]+$/.test(hex)) return null
  return hex
}

function teamIdentifier(fromCodesignOutput) {
  for (const line of String(fromCodesignOutput).split(/\r?\n/)) {
    const trimmed = line.trim()
    if (trimmed.startsWith('TeamIdentifier=')) {
      const value = trimmed.slice('TeamIdentifier='.length)
      return value === 'not set' ? null : value
    }
  }
  return null
}

let failed = 0
function assert(cond, msg) {
  if (!cond) {
    console.error('FAIL:', msg)
    failed++
  } else {
    console.log('ok:', msg)
  }
}

assert(
  isAllowedZipURL(
    'https://github.com/mponzo/MacCleaner/releases/download/v0.3.0/MacCleaner-0.3.0.zip',
  ),
  'allows official release zip_url',
)
assert(
  !isAllowedZipURL('https://github.com/evil/malware/releases/download/v1/x.zip'),
  'rejects other repos',
)
assert(
  !isAllowedZipURL('http://github.com/mponzo/MacCleaner/releases/download/v1/x.zip'),
  'rejects http',
)
assert(
  !isAllowedZipURL(
    'https://objects.githubusercontent.com/github-production-release-asset/123/x',
  ),
  'rejects CDN as declared zip_url',
)
assert(isAllowedDownloadHost('objects.githubusercontent.com'), 'allows objects CDN host')
assert(!isAllowedDownloadHost('evil.example'), 'rejects unknown host')
assert(
  normalizeSHA256Hex('  ' + 'ab'.repeat(32).toUpperCase() + '  ') === 'ab'.repeat(32),
  'normalizes sha256 hex',
)
assert(normalizeSHA256Hex('deadbeef') === null, 'rejects short digest')
assert(
  teamIdentifier('TeamIdentifier=T6EB446J72\n') === 'T6EB446J72',
  'parses TeamIdentifier',
)
assert(teamIdentifier('TeamIdentifier=not set\n') === null, 'rejects not set TeamIdentifier')

if (failed) {
  console.error(`\n${failed} assertion(s) failed`)
  process.exit(1)
}
console.log('\nAll AppUpdateTrust mirror checks passed')
