def remove_duplicates(text):
    unique_text = ""

    for char in text:
        if char not in unique_text:
            unique_text += char

    return unique_text


print(remove_duplicates("programming"))
print(remove_duplicates("mississippi"))