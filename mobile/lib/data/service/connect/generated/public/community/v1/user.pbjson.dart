// This is a generated file - do not edit.
//
// Generated from public/community/v1/user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

import '../../../google/protobuf/timestamp.pbjson.dart' as $0;
import 'organization.pbjson.dart' as $1;

@$core.Deprecated('Use updateMyProfileRequestDescriptor instead')
const UpdateMyProfileRequest$json = {
  '1': 'UpdateMyProfileRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'name', '17': true},
    {'1': 'bio', '3': 2, '4': 1, '5': 9, '9': 1, '10': 'bio', '17': true},
  ],
  '8': [
    {'1': '_name'},
    {'1': '_bio'},
  ],
};

/// Descriptor for `UpdateMyProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileRequestDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVNeVByb2ZpbGVSZXF1ZXN0EhcKBG5hbWUYASABKAlIAFIEbmFtZYgBARIVCgNiaW'
        '8YAiABKAlIAVIDYmlviAEBQgcKBV9uYW1lQgYKBF9iaW8=');

@$core.Deprecated('Use updateMyProfileResponseDescriptor instead')
const UpdateMyProfileResponse$json = {
  '1': 'UpdateMyProfileResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `UpdateMyProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileResponseDescriptor =
    $convert.base64Decode(
        'ChdVcGRhdGVNeVByb2ZpbGVSZXNwb25zZRItCgR1c2VyGAEgASgLMhkucHVibGljLmNvbW11bm'
        'l0eS52MS5Vc2VyUgR1c2Vy');

@$core.Deprecated('Use getUserProfileRequestDescriptor instead')
const GetUserProfileRequest$json = {
  '1': 'GetUserProfileRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetUserProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileRequestDescriptor =
    $convert.base64Decode(
        'ChVHZXRVc2VyUHJvZmlsZVJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use getUserProfileResponseDescriptor instead')
const GetUserProfileResponse$json = {
  '1': 'GetUserProfileResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.User',
      '10': 'user'
    },
    {'1': 'is_login_user', '3': 2, '4': 1, '5': 8, '10': 'isLoginUser'},
  ],
};

/// Descriptor for `GetUserProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileResponseDescriptor = $convert.base64Decode(
    'ChZHZXRVc2VyUHJvZmlsZVJlc3BvbnNlEi0KBHVzZXIYASABKAsyGS5wdWJsaWMuY29tbXVuaX'
    'R5LnYxLlVzZXJSBHVzZXISIgoNaXNfbG9naW5fdXNlchgCIAEoCFILaXNMb2dpblVzZXI=');

@$core.Deprecated('Use createMyAvatarUploadRequestDescriptor instead')
const CreateMyAvatarUploadRequest$json = {
  '1': 'CreateMyAvatarUploadRequest',
  '2': [
    {'1': 'filename', '3': 1, '4': 1, '5': 9, '10': 'filename'},
    {'1': 'content_type', '3': 2, '4': 1, '5': 9, '10': 'contentType'},
    {'1': 'size_bytes', '3': 3, '4': 1, '5': 4, '10': 'sizeBytes'},
  ],
};

/// Descriptor for `CreateMyAvatarUploadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createMyAvatarUploadRequestDescriptor =
    $convert.base64Decode(
        'ChtDcmVhdGVNeUF2YXRhclVwbG9hZFJlcXVlc3QSGgoIZmlsZW5hbWUYASABKAlSCGZpbGVuYW'
        '1lEiEKDGNvbnRlbnRfdHlwZRgCIAEoCVILY29udGVudFR5cGUSHQoKc2l6ZV9ieXRlcxgDIAEo'
        'BFIJc2l6ZUJ5dGVz');

@$core.Deprecated('Use createMyAvatarUploadResponseDescriptor instead')
const CreateMyAvatarUploadResponse$json = {
  '1': 'CreateMyAvatarUploadResponse',
  '2': [
    {
      '1': 'presigned_post_url',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'presignedPostUrl'
    },
    {
      '1': 'form_fields',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.public.community.v1.CreateMyAvatarUploadResponse.FormFieldsEntry',
      '10': 'formFields'
    },
    {'1': 'object_key', '3': 3, '4': 1, '5': 9, '10': 'objectKey'},
    {
      '1': 'expires_at',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expiresAt'
    },
    {'1': 'max_size_bytes', '3': 5, '4': 1, '5': 4, '10': 'maxSizeBytes'},
    {
      '1': 'allowed_content_type',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'allowedContentType'
    },
  ],
  '3': [CreateMyAvatarUploadResponse_FormFieldsEntry$json],
};

@$core.Deprecated('Use createMyAvatarUploadResponseDescriptor instead')
const CreateMyAvatarUploadResponse_FormFieldsEntry$json = {
  '1': 'FormFieldsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `CreateMyAvatarUploadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createMyAvatarUploadResponseDescriptor = $convert.base64Decode(
    'ChxDcmVhdGVNeUF2YXRhclVwbG9hZFJlc3BvbnNlEiwKEnByZXNpZ25lZF9wb3N0X3VybBgBIA'
    'EoCVIQcHJlc2lnbmVkUG9zdFVybBJiCgtmb3JtX2ZpZWxkcxgCIAMoCzJBLnB1YmxpYy5jb21t'
    'dW5pdHkudjEuQ3JlYXRlTXlBdmF0YXJVcGxvYWRSZXNwb25zZS5Gb3JtRmllbGRzRW50cnlSCm'
    'Zvcm1GaWVsZHMSHQoKb2JqZWN0X2tleRgDIAEoCVIJb2JqZWN0S2V5EjkKCmV4cGlyZXNfYXQY'
    'BCABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUglleHBpcmVzQXQSJAoObWF4X3Npem'
    'VfYnl0ZXMYBSABKARSDG1heFNpemVCeXRlcxIwChRhbGxvd2VkX2NvbnRlbnRfdHlwZRgGIAEo'
    'CVISYWxsb3dlZENvbnRlbnRUeXBlGj0KD0Zvcm1GaWVsZHNFbnRyeRIQCgNrZXkYASABKAlSA2'
    'tleRIUCgV2YWx1ZRgCIAEoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use finalizeMyAvatarUploadRequestDescriptor instead')
const FinalizeMyAvatarUploadRequest$json = {
  '1': 'FinalizeMyAvatarUploadRequest',
  '2': [
    {'1': 'object_key', '3': 1, '4': 1, '5': 9, '10': 'objectKey'},
  ],
};

/// Descriptor for `FinalizeMyAvatarUploadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List finalizeMyAvatarUploadRequestDescriptor =
    $convert.base64Decode(
        'Ch1GaW5hbGl6ZU15QXZhdGFyVXBsb2FkUmVxdWVzdBIdCgpvYmplY3Rfa2V5GAEgASgJUglvYm'
        'plY3RLZXk=');

@$core.Deprecated('Use finalizeMyAvatarUploadResponseDescriptor instead')
const FinalizeMyAvatarUploadResponse$json = {
  '1': 'FinalizeMyAvatarUploadResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `FinalizeMyAvatarUploadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List finalizeMyAvatarUploadResponseDescriptor =
    $convert.base64Decode(
        'Ch5GaW5hbGl6ZU15QXZhdGFyVXBsb2FkUmVzcG9uc2USLQoEdXNlchgBIAEoCzIZLnB1YmxpYy'
        '5jb21tdW5pdHkudjEuVXNlclIEdXNlcg==');

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'bio', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'bio', '17': true},
    {
      '1': 'avatar_url',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'avatarUrl',
      '17': true
    },
    {
      '1': 'organization',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.public.community.v1.Organization',
      '10': 'organization'
    },
  ],
  '8': [
    {'1': '_bio'},
    {'1': '_avatar_url'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgRuYW1lGAIgASgJUgRuYW1lEhUKA2'
    'JpbxgDIAEoCUgAUgNiaW+IAQESIgoKYXZhdGFyX3VybBgEIAEoCUgBUglhdmF0YXJVcmyIAQES'
    'RQoMb3JnYW5pemF0aW9uGAUgASgLMiEucHVibGljLmNvbW11bml0eS52MS5Pcmdhbml6YXRpb2'
    '5SDG9yZ2FuaXphdGlvbkIGCgRfYmlvQg0KC19hdmF0YXJfdXJs');

const $core.Map<$core.String, $core.dynamic> UserServiceBase$json = {
  '1': 'UserService',
  '2': [
    {
      '1': 'UpdateMyProfile',
      '2': '.public.community.v1.UpdateMyProfileRequest',
      '3': '.public.community.v1.UpdateMyProfileResponse'
    },
    {
      '1': 'GetUserProfile',
      '2': '.public.community.v1.GetUserProfileRequest',
      '3': '.public.community.v1.GetUserProfileResponse'
    },
    {
      '1': 'CreateMyAvatarUpload',
      '2': '.public.community.v1.CreateMyAvatarUploadRequest',
      '3': '.public.community.v1.CreateMyAvatarUploadResponse'
    },
    {
      '1': 'FinalizeMyAvatarUpload',
      '2': '.public.community.v1.FinalizeMyAvatarUploadRequest',
      '3': '.public.community.v1.FinalizeMyAvatarUploadResponse'
    },
  ],
};

@$core.Deprecated('Use userServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    UserServiceBase$messageJson = {
  '.public.community.v1.UpdateMyProfileRequest': UpdateMyProfileRequest$json,
  '.public.community.v1.UpdateMyProfileResponse': UpdateMyProfileResponse$json,
  '.public.community.v1.User': User$json,
  '.public.community.v1.Organization': $1.Organization$json,
  '.public.community.v1.GetUserProfileRequest': GetUserProfileRequest$json,
  '.public.community.v1.GetUserProfileResponse': GetUserProfileResponse$json,
  '.public.community.v1.CreateMyAvatarUploadRequest':
      CreateMyAvatarUploadRequest$json,
  '.public.community.v1.CreateMyAvatarUploadResponse':
      CreateMyAvatarUploadResponse$json,
  '.public.community.v1.CreateMyAvatarUploadResponse.FormFieldsEntry':
      CreateMyAvatarUploadResponse_FormFieldsEntry$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.public.community.v1.FinalizeMyAvatarUploadRequest':
      FinalizeMyAvatarUploadRequest$json,
  '.public.community.v1.FinalizeMyAvatarUploadResponse':
      FinalizeMyAvatarUploadResponse$json,
};

/// Descriptor for `UserService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userServiceDescriptor = $convert.base64Decode(
    'CgtVc2VyU2VydmljZRJsCg9VcGRhdGVNeVByb2ZpbGUSKy5wdWJsaWMuY29tbXVuaXR5LnYxLl'
    'VwZGF0ZU15UHJvZmlsZVJlcXVlc3QaLC5wdWJsaWMuY29tbXVuaXR5LnYxLlVwZGF0ZU15UHJv'
    'ZmlsZVJlc3BvbnNlEmkKDkdldFVzZXJQcm9maWxlEioucHVibGljLmNvbW11bml0eS52MS5HZX'
    'RVc2VyUHJvZmlsZVJlcXVlc3QaKy5wdWJsaWMuY29tbXVuaXR5LnYxLkdldFVzZXJQcm9maWxl'
    'UmVzcG9uc2USewoUQ3JlYXRlTXlBdmF0YXJVcGxvYWQSMC5wdWJsaWMuY29tbXVuaXR5LnYxLk'
    'NyZWF0ZU15QXZhdGFyVXBsb2FkUmVxdWVzdBoxLnB1YmxpYy5jb21tdW5pdHkudjEuQ3JlYXRl'
    'TXlBdmF0YXJVcGxvYWRSZXNwb25zZRKBAQoWRmluYWxpemVNeUF2YXRhclVwbG9hZBIyLnB1Ym'
    'xpYy5jb21tdW5pdHkudjEuRmluYWxpemVNeUF2YXRhclVwbG9hZFJlcXVlc3QaMy5wdWJsaWMu'
    'Y29tbXVuaXR5LnYxLkZpbmFsaXplTXlBdmF0YXJVcGxvYWRSZXNwb25zZQ==');
