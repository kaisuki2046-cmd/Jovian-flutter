export const profileVisibility = Object.freeze({ displayName: true, bio: true });

export function publicProfile(user) {
  return {
    id: user.id, email: user.email, displayName: user.display_name, bio: user.bio, hasPassword: Boolean(user.password_hash),
    visibility: profileVisibility,
  };
}

export function profileForVisitor(user) {
  return {
    displayName: user.display_name,
    ...(user.bio && { bio: user.bio }),
  };
}

export function profileInput(body) {
  const displayName = typeof body.displayName === 'string' ? body.displayName.trim() : '';
  const bio = typeof body.bio === 'string' ? body.bio.trim() : null;
  if (!displayName || Array.from(displayName).length > 40 || bio === null || Array.from(bio).length > 160) {
    return;
  }
  const { visibility } = body;
  // Older clients may still send the retired visibility switches.
  if (visibility !== undefined &&
      (typeof visibility?.displayName !== 'boolean' || typeof visibility?.bio !== 'boolean')) return;
  return { displayName, bio };
}
