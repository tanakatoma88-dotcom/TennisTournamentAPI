using System.Text.Json;
using System.Text.Json.Serialization;

namespace TennisTournamentAPIs.Converters
{
    /// <summary>
    /// Custom JSON converter that handles conversion of string values to integers.
    /// This allows the API to accept both "drawSize": 64 and "drawSize": "64"
    /// </summary>
    public class StringToIntConverter : JsonConverter<int>
    {
        public override int Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
        {
            switch (reader.TokenType)
            {
                case JsonTokenType.Number:
                    // If it's already a number, read it directly
                    if (reader.TryGetInt32(out int intValue))
                    {
                        return intValue;
                    }
                    else
                    {
                        // If it's a number but doesn't fit in int32, try to parse as long then convert
                        if (reader.TryGetInt64(out long longValue))
                        {
                            return (int)longValue;
                        }
                    }
                    break;

                case JsonTokenType.String:
                    // If it's a string, try to parse it
                    string? stringValue = reader.GetString();
                    if (int.TryParse(stringValue, out int result))
                    {
                        return result;
                    }
                    else if (long.TryParse(stringValue, out long longResult))
                    {
                        return (int)longResult;
                    }
                    break;

                case JsonTokenType.Null:
                    // Return default (0) for null values
                    return 0;
            }

            throw new JsonException($"Unable to convert \"{reader.GetString()}\" to int32.");
        }

        public override void Write(Utf8JsonWriter writer, int value, JsonSerializerOptions options)
        {
            // Always write as number
            writer.WriteNumberValue(value);
        }
    }
}
